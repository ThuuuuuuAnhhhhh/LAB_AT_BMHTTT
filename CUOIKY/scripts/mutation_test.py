"""Kiem tra chat luong bo kich ban bang dot bien luat (mutation testing).
Moi 'dot bien' = xoa mot dieu kien trong luat, hoac doi mot phep so sanh sat bien.
Dot bien 'bi bat' neu it nhat mot kich ban cho ket qua sai. Dot bien song sot = bo kich ban chua phat hien.
Can: python3 va OPA 1.21.2 (bien opa trong PATH hoac doi OPA_BIN). Chay tu thu muc du an."""
import json, os, re, shutil, subprocess, sys, tempfile

OPA = os.environ.get("OPA_BIN", "opa")
SRC = "policies/authz_ctx.rego"
lines = open(SRC, encoding="utf8").read().split("\n")

# xac dinh thoi diem dang trong than mot luat (dong bat dau luat ket thuc bang '{', ket thuc o dong '}')
mutants = []
rule_name = None
for i, ln in enumerate(lines):
    m = re.match(r'^(permit|deny) contains "([A-Z]\d+\w*)" if \{', ln)
    if m:
        rule_name = m.group(2); continue
    if ln.startswith("touches_identity if {"):
        rule_name = "touches_identity"; continue
    if ln.startswith("}"):
        rule_name = None; continue
    if rule_name and ln.startswith("    ") and ln.strip():
        mutants.append((i, rule_name, "xoa dieu kien", ""))
        t = ln
        for a, b in (("<", "<="), (">=", ">")):
            if re.search(r"\s%s\s" % re.escape(a), t) and "in {" not in t:
                mutants.append((i, rule_name, "doi %s thanh %s" % (a, b), re.sub(r"(\s)%s(\s)" % re.escape(a), r"\1%s\2" % b, t, count=1)))
                break

def run(tmp):
    r = subprocess.run([OPA, "eval", "-d", tmp + "/policies", "-d", "data", "data.dvr.metrics.by_set", "-f", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None
    d = json.loads(r.stdout)["result"][0]["expressions"][0]["value"]
    return {k: v["false_allow"] + v["false_deny"] for k, v in d.items() if k.endswith("variant")}

base = run(".")
assert base and sum(base.values()) == 0, "luat goc phai khong co loi: %s" % base
out = []
for (i, rule, kind, repl) in mutants:
    tmp = tempfile.mkdtemp()
    shutil.copytree("policies", tmp + "/policies")
    new = list(lines)
    new[i] = repl if repl else None
    text = "\n".join(l for l in new if l is not None)
    open(tmp + "/policies/authz_ctx.rego", "w", encoding="utf8").write(text)
    res = run(tmp)
    shutil.rmtree(tmp, ignore_errors=True)
    if res is None:
        out.append({"line": i + 1, "rule": rule, "mutation": kind, "text": lines[i].strip(), "status": "loi_cu_phap"}); continue
    killed_by = [k.replace("_variant", "") for k, v in res.items() if v > 0]
    out.append({"line": i + 1, "rule": rule, "mutation": kind, "text": lines[i].strip(),
                "status": "bi_bat" if killed_by else "song_sot", "killed_by_sets": killed_by})
valid = [o for o in out if o["status"] != "loi_cu_phap"]
killed = [o for o in valid if o["status"] == "bi_bat"]
summary = {"mutants": len(valid), "killed": len(killed), "survived": len(valid) - len(killed),
           "mutation_score_pct": round(100 * len(killed) / len(valid), 1),
           "killed_only_by_heldout_or_ctx": len([o for o in killed if "dev" not in o["killed_by_sets"]]),
           "invalid_syntax": len(out) - len(valid)}
json.dump({"summary": summary, "mutants": out}, open("results/mutation_report.json", "w"), indent=1, ensure_ascii=False)
print(json.dumps(summary))
for o in valid:
    if o["status"] == "song_sot":
        print("SONG SOT dong %d %s: %s -> %s" % (o["line"], o["rule"], o["mutation"], o["text"]))

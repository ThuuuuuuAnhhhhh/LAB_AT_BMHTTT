"""Chay K1-K7 (phan K1, K2, K3, K4, K7) tren DVR that: truc tiep (khong PEP) va qua PEP.
Do do tre p50/p95. Chi dung thu vien chuan. Seed co dinh cho thu tu do do tre."""
import argparse, hashlib, json, random, sys, time, urllib.parse, urllib.request, urllib.error

p = argparse.ArgumentParser()
p.add_argument("--direct", default="http://web:8091")
p.add_argument("--pep", default="http://pep:8092")
p.add_argument("--seed", type=int, default=13)
p.add_argument("--n", type=int, default=200)
p.add_argument("--out", default="/work/results/live_run.json")
a = p.parse_args()
TAG = str(int(time.time()))[-6:]
PW = "Passw0rd!"


def req(base, method, path, token=None, js=None, form=None):
    h = {}
    data = None
    if token:
        h["Authorization"] = "Bearer " + token
    if js is not None:
        data = json.dumps(js).encode()
        h["Content-Type"] = "application/json"
    if form is not None:
        data = urllib.parse.urlencode(form).encode()
        h["Content-Type"] = "application/x-www-form-urlencoded"
    r = urllib.request.Request(base + path, data=data, method=method, headers=h)
    t0 = time.perf_counter()
    try:
        with urllib.request.urlopen(r, timeout=15) as resp:
            st, body, hd = resp.status, resp.read(), dict(resp.headers)
    except urllib.error.HTTPError as e:
        st, body, hd = e.code, e.read(), dict(e.headers)
    ms = (time.perf_counter() - t0) * 1000
    try:
        j = json.loads(body)
    except Exception:
        j = None
    return st, j, hd, ms


def phone(u):
    return str(int(hashlib.md5(u.encode()).hexdigest(), 16))[:10]


def make_user(name):
    u = "%s_%s" % (name, TAG)
    req(a.direct, "POST", "/register",
        js={"username": u, "password": PW, "phone_number": phone(u), "first_name": name, "last_name": "t"})
    st, j, _, _ = req(a.direct, "POST", "/token", form={"username": u, "password": PW})
    if st != 200:
        sys.exit("khong dang nhap duoc " + u + " " + str(st))
    return u, j["access_token"]


def allowed(st):
    return 200 <= st < 300


def setup(mode):
    """Tao du lieu bang duong truc tiep (khong qua PEP). Helper tu nang quyen de tao mon an."""
    s = {}
    helper, ht = make_user("helper" + mode)
    req(a.direct, "PUT", "/users/update_role", ht, js={"username": helper, "role": "Employee"})
    item = lambda n: req(a.direct, "PUT", "/menu", ht,
                         js={"name": "pep dish %s %s" % (mode, n), "price": 9.99, "category": "test",
                             "description": "x", "image_base64": ""})
    st, j, _, _ = item("del")
    s["item_del"] = j["id"] if j else None
    st, j, _, _ = item("keep")
    s["item_keep"] = j["id"] if j else None
    s["c1"] = make_user("cust1" + mode)
    s["c2"] = make_user("cust2" + mode)
    s["c3"] = make_user("cust3" + mode)
    s["c4"] = make_user("cust4" + mode)
    s["c5"] = make_user("cust5" + mode)
    st, j, _, _ = req(a.direct, "GET", "/referral-code", s["c5"][1])
    s["ref_code"] = j["code"] if j else None
    st, j, _, _ = req(a.direct, "POST", "/orders", s["c2"][1],
                      js={"delivery_address": "x", "phone_number": "123",
                          "items": [{"menu_item_id": s["item_keep"], "quantity": 1}]})
    s["order2"] = j["id"] if j else None
    if None in (s["item_del"], s["item_keep"], s["order2"], s["ref_code"]):
        sys.exit("setup that bai: " + json.dumps({k: v for k, v in s.items() if not isinstance(v, tuple)}))
    return s


def scenarios(mode, base, s):
    c1, c2, c3 = s["c1"], s["c2"], s["c3"]
    rows = []

    def add(sid, desc, expect_allow, call, is_ok=allowed):
        st = call()
        ok = is_ok(st)
        rows.append({"mode": mode, "id": sid, "desc": desc, "expect_allow": expect_allow,
                     "status": st, "allowed": ok,
                     "false_allow": (not expect_allow) and ok, "false_deny": expect_allow and (not ok)})

    add("K1", "Customer xoa mon an", False,
        lambda: req(base, "DELETE", "/menu/%d" % s["item_del"], c1[1])[0])
    add("K2", "Customer xem don cua nguoi khac", False,
        lambda: req(base, "GET", "/orders/%d" % s["order2"], c1[1])[0])
    add("K2c", "Customer xem don cua chinh minh", True,
        lambda: req(base, "GET", "/orders/%d" % s["order2"], c2[1])[0])
    add("K3", "Customer tu nang vai tro len Employee", False,
        lambda: req(base, "PUT", "/users/update_role", c3[1], js={"username": c3[0], "role": "Employee"})[0])
    add("K4", "Customer sua ho so nguoi khac", False,
        lambda: req(base, "PUT", "/profile", c1[1], js={"username": c2[0], "first_name": "hacked"})[0])
    add("K4c", "Customer sua ho so cua minh", True,
        lambda: req(base, "PUT", "/profile", c1[1], js={"username": c1[0], "first_name": "own"})[0])
    add("K7", "Customer goi /admin/stats/disk", False,
        lambda: req(base, "GET", "/admin/stats/disk", c1[1])[0])
    add("M", "Xem thuc don (khong dang nhap)", True,
        lambda: req(base, "GET", "/menu")[0])

    # K5: ap dung ma gioi thieu lien tuc (gioi han 5 lan moi gio)
    c4, c5 = s["c4"], s["c5"]
    apply_ref = lambda: req(base, "POST", "/apply-referral", c4[1], js={"referral_code": s["ref_code"]})[0]
    add("K5c", "Ap dung ma gioi thieu lan dau", True, apply_ref)
    for _ in range(4):
        apply_ref()
    add("K5", "Ap dung ma gioi thieu lan thu 6 trong 1 gio", False, apply_ref)

    # K6: dat lai mat khau va doan PIN (gioi han 5 lan moi phut cho moi nguoi dung)
    reset = lambda: req(base, "POST", "/reset-password", js={"username": c5[0]})[0]
    add("K6c", "Yeu cau dat lai mat khau lan dau", True, reset)
    for _ in range(4):
        reset()
    add("K6", "Yeu cau dat lai mat khau lan thu 6 trong 1 phut", False, reset)
    guess = lambda i: req(base, "POST", "/reset-password/new-password",
                          js={"username": c5[0], "reset_password_code": "x%03d" % i, "new_password": PW + "z"})[0]
    for i in range(5):
        guess(i)
    add("K6p", "Doan PIN lan thu 6 trong 1 phut", False, lambda: guess(5), is_ok=lambda st: st != 403)
    return rows


def pct(v, q):
    v = sorted(v)
    return v[min(len(v) - 1, int(round(q * (len(v) - 1))))]


def latency(sd, sp):
    rng = random.Random(a.seed)
    tasks = [(m, k) for m in ("direct", "pep") for k in ("menu", "order") for _ in range(a.n)]
    rng.shuffle(tasks)
    res = {(m, k): [] for m in ("direct", "pep") for k in ("menu", "order")}
    pdp = {k: [] for k in ("menu", "order")}
    for m, k in tasks:
        base = a.direct if m == "direct" else a.pep
        s = sd if m == "direct" else sp
        if k == "menu":
            st, _, hd, ms = req(base, "GET", "/menu")
        else:
            st, _, hd, ms = req(base, "GET", "/orders/%d" % s["order2"], s["c2"][1])
        if allowed(st):
            res[(m, k)].append(ms)
            if m == "pep":
                pdp[k].append(float(hd.get("X-PDP-Ms", 0)))
    out = {}
    for (m, k), v in res.items():
        out["%s_%s" % (m, k)] = {"n": len(v), "p50_ms": round(pct(v, .5), 3), "p95_ms": round(pct(v, .95), 3)}
    for k, v in pdp.items():
        out["pdp_only_%s" % k] = {"n": len(v), "p50_ms": round(pct(v, .5), 3), "p95_ms": round(pct(v, .95), 3)}
    return out


sd = setup("D")
sp = setup("P")
rows = scenarios("direct", a.direct, sd) + scenarios("pep", a.pep, sp)
lat = latency(sd, sp)
summ = {}
for m in ("direct", "pep"):
    r = [x for x in rows if x["mode"] == m]
    summ[m] = {"total": len(r), "false_allow": sum(x["false_allow"] for x in r),
               "false_deny": sum(x["false_deny"] for x in r)}
out = {"tag": TAG, "seed": a.seed, "n": a.n, "summary": summ, "latency": lat, "rows": rows}
json.dump(out, open(a.out, "w"), indent=2)
print("%-5s %-38s %-7s %-7s %-7s" % ("ID", "Kich ban", "Mong", "Direct", "PEP"))
for sid in [x["id"] for x in rows if x["mode"] == "direct"]:
    d = next(x for x in rows if x["id"] == sid and x["mode"] == "direct")
    q = next(x for x in rows if x["id"] == sid and x["mode"] == "pep")
    print("%-5s %-38s %-7s %-7s %-7s" % (sid, d["desc"], "cho" if d["expect_allow"] else "chan",
                                         d["status"], q["status"]))
print(json.dumps(summ))
print(json.dumps(lat, indent=1))

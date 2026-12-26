"""PEP (Policy Enforcement Point) dat truoc DVR API.
Moi request: lay thuoc tinh nguoi goi tu DVR (/profile), dung input ABAC, hoi OPA (PDP),
cho phep thi chuyen tiep len DVR, khong thi tra 403. Mac dinh tu choi (fail-closed).
Chi dung thu vien chuan cua Python."""
import json, os, re, threading, time, urllib.request, urllib.error
from collections import defaultdict, deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

UPSTREAM = os.environ.get("UPSTREAM", "http://web:8091")
OPA = os.environ.get("OPA", "http://opa-pdp:8181/v1/data/dvr/authz/allow")
PORT = int(os.environ.get("PORT", "8092"))
PUBLIC = {("POST", "/token"), ("POST", "/register"), ("GET", "/healthcheck"),
          ("GET", "/docs"), ("GET", "/openapi.json"), ("GET", "/redoc")}


def call(method, url, headers=None, body=None, timeout=10):
    req = urllib.request.Request(url, data=body, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, dict(r.headers), r.read()
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), e.read()
    except Exception as e:  # upstream khong toi duoc
        return 502, {}, json.dumps({"detail": str(e)}).encode()


class Window:
    """Dem so yeu cau da duoc giu cho trong cua so truot (giay), luu trong bo nho cua PEP.
    reserve() dem va giu cho trong mot buoc (co khoa) de nhieu yeu cau song song khong vuot gioi han."""

    def __init__(self):
        self.lock = threading.Lock()
        self.d = defaultdict(deque)

    def reserve(self, key, seconds):
        now = time.time()
        with self.lock:
            q = self.d[key]
            while q and now - q[0] > seconds:
                q.popleft()
            n = len(q)
            q.append(now)
            return n, now

    def release(self, key, token):
        with self.lock:
            try:
                self.d[key].remove(token)
            except ValueError:
                pass


WIN = Window()


def get_json(path, auth):
    st, _, b = call("GET", UPSTREAM + path, {"Authorization": auth})
    if st != 200:
        return None
    try:
        return json.loads(b)
    except Exception:
        return None


def build_input(method, path, auth, body):
    """Tra ve (input, ly_do). input = None nghia la tu choi ngay."""
    if method == "GET" and path == "/menu":
        return {"subject": {}, "action": "read", "resource": {"type": "menu"}}, "ok"
    if not auth:
        return None, "no token"
    me = get_json("/profile", auth)
    if not me:
        return None, "cannot resolve subject"
    subject = {"username": me.get("username"), "role": me.get("role")}
    data = {}
    if body:
        try:
            data = json.loads(body)
        except Exception:
            data = {}

    if path == "/menu" and method == "PUT":
        return {"subject": subject, "action": "create", "resource": {"type": "menu"}}, "ok"
    m = re.fullmatch(r"/menu/(\d+)", path)
    if m and method in ("PUT", "DELETE"):
        act = "delete" if method == "DELETE" else "update"
        return {"subject": subject, "action": act, "resource": {"type": "menu", "id": int(m.group(1))}}, "ok"
    if method == "GET" and path == "/orders":
        return {"subject": subject, "action": "read",
                "resource": {"type": "order", "owner": subject["username"]}}, "ok"
    m = re.fullmatch(r"/orders/(\d+)", path)
    if m and method == "GET":
        own = get_json("/orders?limit=1000", auth) or []
        own_ids = {o.get("id") for o in own}
        owner = subject["username"] if int(m.group(1)) in own_ids else "other"
        return {"subject": subject, "action": "read",
                "resource": {"type": "order", "id": int(m.group(1)), "owner": owner}}, "ok"
    if method == "PUT" and path == "/profile":
        fields = [k for k, v in data.items() if k != "username" or v != me.get("username")]
        return {"subject": subject, "action": "update",
                "resource": {"type": "profile", "owner": data.get("username"), "fields": fields}}, "ok"
    if method == "PUT" and path == "/users/update_role":
        return {"subject": subject, "action": "update",
                "resource": {"type": "user_role", "owner": data.get("username"),
                             "new_role": data.get("role")}}, "ok"
    if method == "GET" and path == "/admin/stats/disk":
        return {"subject": subject, "action": "read", "resource": {"type": "admin_stats"}}, "ok"
    return None, "no policy for this route"


def build_input_ex(method, path, auth, body):
    """Them K5 (apply-referral) va K6 (reset-password). Tra ve (input, ly_do, rec).
    rec = (khoa, token) neu da giu cho trong cua so dem; phai tra lai neu bi tu choi."""
    data = {}
    if body:
        try:
            data = json.loads(body)
            if not isinstance(data, dict):
                data = {}
        except Exception:
            data = {}
    if method == "POST" and path in ("/reset-password", "/reset-password/new-password"):
        kind = "reset" if path == "/reset-password" else "pin"
        key = (kind, str(data.get("username") or "?").lower())
        n, tok = WIN.reserve(key, 60)
        return ({"subject": {"username": "anonymous"}, "action": "request",
                 "resource": {"type": "password_reset"},
                 "context": {"requests_last_minute": n}}, "ok", (key, tok))
    if method == "POST" and path == "/apply-referral":
        if not auth:
            return None, "no token", None
        me = get_json("/profile", auth)
        if not me:
            return None, "cannot resolve subject", None
        key = ("coupon", me.get("username"))
        n, tok = WIN.reserve(key, 3600)
        return ({"subject": {"username": me.get("username"), "role": me.get("role")},
                 "action": "apply", "resource": {"type": "coupon"},
                 "context": {"coupon_used": False, "apply_count_last_hour": n}}, "ok", (key, tok))
    inp, why = build_input(method, path, auth, body)
    return inp, why, None


def decide(inp):
    st, _, b = call("POST", OPA, {"Content-Type": "application/json"},
                    json.dumps({"input": inp}).encode(), timeout=5)
    if st != 200:
        print("PDP loi", st, b[:200], flush=True)
        return False  # fail-closed
    res = json.loads(b).get("result")
    if res is not True:
        print("PDP tu choi", json.dumps(inp), flush=True)
    return res is True


class H(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *a):
        pass

    def handle_any(self):
        t0 = time.perf_counter()
        path = self.path.split("?")[0]
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n) if n else b""
        auth = self.headers.get("Authorization")
        pdp_ms = 0.0
        if (self.command, path) in PUBLIC:
            allow, why = True, "public"
        else:
            inp, why, rec = build_input_ex(self.command, path, auth, body)
            if inp is None:
                allow = False
            else:
                t1 = time.perf_counter()
                allow = decide(inp)
                pdp_ms = (time.perf_counter() - t1) * 1000
                why = "pdp"
                if rec and not allow:
                    WIN.release(*rec)
        if allow:
            hdrs = {k: v for k, v in self.headers.items()
                    if k.lower() in ("authorization", "content-type", "accept")}
            st, rh, rb = call(self.command, UPSTREAM + self.path, hdrs, body or None)
            ctype = rh.get("Content-Type", "application/json")
        else:
            st, ctype = 403, "application/json"
            rb = json.dumps({"detail": "Denied by ABAC PEP", "reason": why}).encode()
        total = (time.perf_counter() - t0) * 1000
        self.send_response(st)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(rb)))
        self.send_header("X-PDP-Ms", "%.3f" % pdp_ms)
        self.send_header("X-PEP-Ms", "%.3f" % total)
        self.end_headers()
        self.wfile.write(rb)
        print(json.dumps({"m": self.command, "p": path, "allow": allow, "why": why,
                          "status": st, "pdp_ms": round(pdp_ms, 3), "pep_ms": round(total, 3)}), flush=True)

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = handle_any


if __name__ == "__main__":
    print("PEP nghe cong", PORT, "-> DVR", UPSTREAM, "PDP", OPA, flush=True)
    ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()

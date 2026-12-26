package dvr.compare

import data.dvr.authz
import data.dvr.baseline

decide_baseline(inp) := d if {
    d := baseline.allow with input as inp
}

decide_abac(inp) := d if {
    d := authz.allow with input as inp
}

rows := [row |
    some s in data.scenarios
    object.get(s, "group", "core") == "core"
    row := {
        "id": s.id,
        "note": s.note,
        "expected": s.expected,
        "baseline": decide_baseline(s.input),
        "abac": decide_abac(s.input),
    }
]

summary := {
    "total": count(rows),
    "baseline_false_allow": count([r | some r in rows; r.baseline == true; r.expected == false]),
    "baseline_false_deny": count([r | some r in rows; r.baseline == false; r.expected == true]),
    "abac_false_allow": count([r | some r in rows; r.abac == true; r.expected == false]),
    "abac_false_deny": count([r | some r in rows; r.abac == false; r.expected == true]),
}

# Extended scenarios (K3-K7): ABAC only, the baseline for these endpoints is not modeled yet
ext_rows := [row |
    some s in data.scenarios
    s.group == "ext"
    row := {
        "id": s.id,
        "note": s.note,
        "expected": s.expected,
        "abac": decide_abac(s.input),
    }
]

ext_summary := {
    "total": count(ext_rows),
    "abac_false_allow": count([r | some r in ext_rows; r.abac == true; r.expected == false]),
    "abac_false_deny": count([r | some r in ext_rows; r.abac == false; r.expected == true]),
}

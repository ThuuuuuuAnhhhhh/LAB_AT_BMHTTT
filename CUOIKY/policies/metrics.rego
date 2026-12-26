package dvr.metrics

import data.dvr.authz
import data.dvr.authz_ctx

dec_base(i) := d if { d := authz.allow with input as i }

dec_ctx(i) := d if { d := authz_ctx.allow with input as i }

pset(i) := p if { p := authz_ctx.permit with input as i }

dset(i) := p if { p := authz_ctx.deny with input as i }

conf(i) := c if { c := authz_ctx.conflict with input as i }

# ---------- scenario sets ----------
dev := [s | some s in data.scenarios]               # S01-S08 and E01-E14, used while writing the rules
heldout := [s | some s in data.heldout]             # H01-H33, written after the rules were frozen
ctx := [s | some s in data.ctx]                     # C01-C12, for the context-aware variant
mut := [s | some s in data.mut]                     # M01-M14, written AFTER mutation testing showed gaps (not held-out)

all_scenarios := array.concat(array.concat(array.concat(dev, heldout), ctx), mut)

# ---------- error counts ----------
decide("abac", i) := dec_base(i)

decide("variant", i) := dec_ctx(i)

errs(set, mode) := {
    "total": count(set),
    "false_allow": count([s | some s in set; decide(mode, s.input) == true; s.expected == false]),
    "false_deny": count([s | some s in set; decide(mode, s.input) == false; s.expected == true]),
}

by_set := {
    "dev_abac": errs(dev, "abac"),
    "dev_variant": errs(dev, "variant"),
    "heldout_abac": errs(heldout, "abac"),
    "heldout_variant": errs(heldout, "variant"),
    "ctx_abac": errs(ctx, "abac"),
    "ctx_variant": errs(ctx, "variant"),
    "mut_abac": errs(mut, "abac"),
    "mut_variant": errs(mut, "variant"),
}

# ---------- duplicates and leakage ----------
inputs_of(set) := {s.input | some s in set}

dup_within(set) := count(set) - count(inputs_of(set))

leakage := {
    "dup_dev": dup_within(dev),
    "dup_heldout": dup_within(heldout),
    "dup_ctx": dup_within(ctx),
    "dup_mut": dup_within(mut),
    "overlap_dev_heldout": count(inputs_of(dev) & inputs_of(heldout)),
    "overlap_dev_ctx": count(inputs_of(dev) & inputs_of(ctx)),
    "overlap_heldout_ctx": count(inputs_of(heldout) & inputs_of(ctx)),
    "overlap_mut_others": count(inputs_of(mut) & (inputs_of(dev) | inputs_of(heldout) | inputs_of(ctx))),
}

# ---------- policy coverage (by scenarios) ----------
all_rules := {
    "P01_menu_read", "P02_menu_write_staff", "P03_order_read_owner", "P04_role_update_chef",
    "P05_profile_update_own", "P06_coupon_apply_limited", "P07_password_reset_limited", "P08_admin_stats_chef",
    "D1_account_locked", "D2_mass_delete", "D3_untrusted_network_sensitive", "D4_unverified_token_sensitive",
}

rules_hit(set) := {r | some s in set; some r in pset(s.input)} | {r | some s in set; some r in dset(s.input)}

pairs := {
    ["menu", "read"], ["menu", "create"], ["menu", "update"], ["menu", "delete"],
    ["order", "read"], ["user_role", "update"], ["profile", "update"],
    ["coupon", "apply"], ["password_reset", "request"], ["admin_stats", "read"],
}

pairs_hit(set) := {[s.input.resource.type, s.input.action] | some s in set} & pairs

coverage_of(set) := {
    "rules_hit": count(rules_hit(set) & all_rules),
    "rules_total": count(all_rules),
    "rule_coverage_pct": round(100 * count(rules_hit(set) & all_rules) / count(all_rules)),
    "pairs_hit": count(pairs_hit(set)),
    "pairs_total": count(pairs),
    "pair_coverage_pct": round(100 * count(pairs_hit(set)) / count(pairs)),
    "rules_never_hit": sort(all_rules - rules_hit(set)),
}

coverage := {
    "dev": coverage_of(dev),
    "dev_plus_heldout": coverage_of(array.concat(dev, heldout)),
    "all": coverage_of(all_scenarios),
}

# ---------- conflict rate on a fixed grid of requests ----------
roles := ["Customer", "Employee", "Chef"]
owners := ["own", "other"]
grid_ctx := [{
    "account_locked": l,
    "network_trusted": n,
    "token_verified": t,
    "menu_deletes_last_minute": m,
    "coupon_used": false,
    "apply_count_last_hour": 1,
    "requests_last_minute": 1,
} |
    some l in [false, true]
    some n in [true, false]
    some t in [true, false]
    some m in [0, 3]
]

grid := [i |
    some role in roles
    some p in pairs
    some o in owners
    some c in grid_ctx
    i := {
        "subject": {"role": role, "username": "u1"},
        "resource": {"type": p[0], "owner": owner_of(o), "new_role": "Employee", "fields": ["full_name"]},
        "action": p[1],
        "context": c,
    }
]

owner_of("own") := "u1"

owner_of("other") := "u2"

permitted := [i | some i in grid; count(pset(i)) > 0]

conflicts := [i | some i in grid; conf(i)]

conflict_stats := {
    "grid_size": count(grid),
    "requests_with_a_permit_rule": count(permitted),
    "conflicts": count(conflicts),
    "conflict_rate_pct_of_permitted": round(10000 * count(conflicts) / count(permitted)) / 100,
    "conflict_rate_pct_of_grid": round(10000 * count(conflicts) / count(grid)) / 100,
    "all_conflicts_resolved_by_deny": count([i | some i in conflicts; dec_ctx(i) == false]) == count(conflicts),
    "variant_allows_but_base_denies": count([i | some i in grid; dec_ctx(i) == true; dec_base(i) == false]),
    "variant_blocks_extra": count([i | some i in grid; dec_ctx(i) == false; dec_base(i) == true]),
    "conflicts_in_benign_context": count([i | some i in conflicts; benign(i)]),
    "conflicts_by_deny_rule": {r: n |
        some r in {"D1_account_locked", "D2_mass_delete", "D3_untrusted_network_sensitive", "D4_unverified_token_sensitive"}
        n := count([i | some i in conflicts; r in dset(i)])
    },
    "conflicts_in_ctx_scenarios": count([s | some s in ctx; conf(s.input)]),
}

benign(i) if {
    i.context.account_locked == false
    i.context.network_trusted == true
    i.context.token_verified == true
    i.context.menu_deletes_last_minute == 0
}

# ---------- ablation: bo tung luat cua bien the, xem kich ban nao doi ket qua ----------
# Bo mot luat cho phep -> mat quyen hop le (false deny). Bo mot luat cam -> de lot (false allow).
decide_without(rid, i) := a if {
    startswith(rid, "P")
    p := pset(i) - {rid}
    a := authz_ctx.allow with input as i with data.dvr.authz_ctx.permit as p
}

decide_without(rid, i) := a if {
    startswith(rid, "D")
    d := dset(i) - {rid}
    a := authz_ctx.allow with input as i with data.dvr.authz_ctx.deny as d
}

ablation := {rid: {
    "false_allow": count([s | some s in all_scenarios; decide_without(rid, s.input) == true; s.expected == false]),
    "false_deny": count([s | some s in all_scenarios; decide_without(rid, s.input) == false; s.expected == true]),
    "scenarios_changed": sort([s.id | some s in all_scenarios; decide_without(rid, s.input) != dec_ctx(s.input)]),
} | some rid in all_rules}

report := {
    "errors": by_set,
    "leakage": leakage,
    "coverage": coverage,
    "conflict": conflict_stats,
    "ablation": ablation,
}

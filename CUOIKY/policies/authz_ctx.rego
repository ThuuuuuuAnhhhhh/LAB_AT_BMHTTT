package dvr.authz_ctx

# Variant of dvr.authz with explicit permit and deny rules.
# Every rule has an id, so a decision can be explained.
# Conflict = at least one permit rule and at least one deny rule match the same request.
# Conflict resolution = deny overrides.

default allow := false

valid_roles := {"Customer", "Employee", "Chef"}

# ---------- permit rules (same logic as dvr.authz) ----------
permit contains "P01_menu_read" if {
    input.resource.type == "menu"
    input.action == "read"
}

permit contains "P02_menu_write_staff" if {
    input.resource.type == "menu"
    input.action in {"create", "update", "delete"}
    input.subject.role in {"Employee", "Chef"}
}

permit contains "P03_order_read_owner" if {
    input.resource.type == "order"
    input.action == "read"
    input.subject.role == "Customer"
    input.resource.owner == input.subject.username
}

permit contains "P04_role_update_chef" if {
    input.resource.type == "user_role"
    input.action == "update"
    input.subject.role == "Chef"
    input.resource.new_role in valid_roles
}

touches_identity if {
    some f in input.resource.fields
    f in {"username", "role"}
}

permit contains "P05_profile_update_own" if {
    input.resource.type == "profile"
    input.action == "update"
    input.subject.username == input.resource.owner
    not touches_identity
}

permit contains "P06_coupon_apply_limited" if {
    input.resource.type == "coupon"
    input.action == "apply"
    input.context.coupon_used == false
    input.context.apply_count_last_hour < 5
}

permit contains "P07_password_reset_limited" if {
    input.resource.type == "password_reset"
    input.action == "request"
    input.context.requests_last_minute < 5
}

permit contains "P08_admin_stats_chef" if {
    input.resource.type == "admin_stats"
    input.action == "read"
    input.subject.role == "Chef"
}

# ---------- deny rules (context aware, new in this variant) ----------
deny contains "D1_account_locked" if {
    input.context.account_locked == true
}

deny contains "D2_mass_delete" if {
    input.resource.type == "menu"
    input.action == "delete"
    input.context.menu_deletes_last_minute >= 3
}

deny contains "D3_untrusted_network_sensitive" if {
    input.resource.type in {"user_role", "admin_stats"}
    input.context.network_trusted == false
}

# DVR does not verify the JWT signature, so a PEP that can verify it passes this flag.
deny contains "D4_unverified_token_sensitive" if {
    input.resource.type in {"user_role", "admin_stats", "profile"}
    input.context.token_verified == false
}

# ---------- decision ----------
default conflict := false

conflict if {
    count(permit) > 0
    count(deny) > 0
}

allow if {
    count(permit) > 0
    count(deny) == 0
}

decision := {
    "allow": allow,
    "permit_rules": sort(permit),
    "deny_rules": sort(deny),
    "conflict": conflict,
}

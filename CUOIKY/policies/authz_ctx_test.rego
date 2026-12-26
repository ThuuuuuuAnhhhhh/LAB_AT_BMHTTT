package dvr.authz_ctx_test

import data.dvr.authz_ctx

chef_role := {"subject": {"role": "Chef", "username": "bob"}, "resource": {"type": "user_role", "new_role": "Employee"}, "action": "update"}

test_same_as_base_without_context if {
    authz_ctx.allow with input as chef_role
}

test_deny_overrides_permit if {
    i := object.union(chef_role, {"context": {"network_trusted": false}})
    not authz_ctx.allow with input as i
    authz_ctx.conflict with input as i
}

test_decision_explains_rules if {
    i := object.union(chef_role, {"context": {"network_trusted": false}})
    d := authz_ctx.decision with input as i
    d.permit_rules == ["P04_role_update_chef"]
    d.deny_rules == ["D3_untrusted_network_sensitive"]
}

test_no_permit_no_conflict if {
    i := {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "menu"}, "action": "delete", "context": {"account_locked": true}}
    not authz_ctx.allow with input as i
    not authz_ctx.conflict with input as i
}

test_mass_delete_blocked if {
    i := {"subject": {"role": "Employee", "username": "e"}, "resource": {"type": "menu"}, "action": "delete", "context": {"menu_deletes_last_minute": 3}}
    not authz_ctx.allow with input as i
}

package dvr.authz_test

import data.dvr.authz

# K3
test_k3_chef_sets_valid_role if {
    authz.allow with input as {"subject": {"role": "Chef", "username": "bob"}, "resource": {"type": "user_role", "new_role": "Employee"}, "action": "update"}
}

test_k3_customer_cannot_change_role if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "user_role", "new_role": "Chef"}, "action": "update"}
}

test_k3_chef_cannot_set_invalid_role if {
    not authz.allow with input as {"subject": {"role": "Chef", "username": "bob"}, "resource": {"type": "user_role", "new_role": "Admin"}, "action": "update"}
}

# K4
test_k4_user_edits_own_profile if {
    authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "profile", "owner": "alice", "fields": ["full_name"]}, "action": "update"}
}

test_k4_user_cannot_edit_other_profile if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "profile", "owner": "carol", "fields": ["full_name"]}, "action": "update"}
}

test_k4_user_cannot_change_username if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "profile", "owner": "alice", "fields": ["username"]}, "action": "update"}
}

# K5
test_k5_fresh_coupon_allowed if {
    authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "coupon"}, "action": "apply", "context": {"coupon_used": false, "apply_count_last_hour": 1}}
}

test_k5_used_coupon_denied if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "coupon"}, "action": "apply", "context": {"coupon_used": true, "apply_count_last_hour": 1}}
}

test_k5_too_many_applies_denied if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "coupon"}, "action": "apply", "context": {"coupon_used": false, "apply_count_last_hour": 5}}
}

# K6
test_k6_normal_reset_allowed if {
    authz.allow with input as {"subject": {"username": "anonymous"}, "resource": {"type": "password_reset"}, "action": "request", "context": {"requests_last_minute": 1}}
}

test_k6_flood_denied if {
    not authz.allow with input as {"subject": {"username": "anonymous"}, "resource": {"type": "password_reset"}, "action": "request", "context": {"requests_last_minute": 20}}
}

# K7
test_k7_chef_reads_admin_stats if {
    authz.allow with input as {"subject": {"role": "Chef", "username": "bob"}, "resource": {"type": "admin_stats"}, "action": "read"}
}

test_k7_customer_denied_admin_stats if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "admin_stats"}, "action": "read"}
}

test_k7_employee_denied_admin_stats if {
    not authz.allow with input as {"subject": {"role": "Employee", "username": "emp1"}, "resource": {"type": "admin_stats"}, "action": "read"}
}

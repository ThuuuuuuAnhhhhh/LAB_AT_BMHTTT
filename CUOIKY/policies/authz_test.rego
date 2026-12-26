package dvr.authz_test

import data.dvr.authz

test_customer_cannot_delete_menu if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "menu"}, "action": "delete"}
}

test_chef_can_delete_menu if {
    authz.allow with input as {"subject": {"role": "Chef", "username": "bob"}, "resource": {"type": "menu"}, "action": "delete"}
}

test_customer_reads_own_order if {
    authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "order", "owner": "alice"}, "action": "read"}
}

test_customer_cannot_read_other_order if {
    not authz.allow with input as {"subject": {"role": "Customer", "username": "alice"}, "resource": {"type": "order", "owner": "carol"}, "action": "read"}
}

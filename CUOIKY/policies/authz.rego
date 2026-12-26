package dvr.authz

default allow := false

allow if {
    input.resource.type == "menu"
    input.action == "read"
}

allow if {
    input.resource.type == "menu"
    input.action in {"create", "update", "delete"}
    input.subject.role in {"Employee", "Chef"}
}

allow if {
    input.resource.type == "order"
    input.action == "read"
    input.subject.role == "Customer"
    input.resource.owner == input.subject.username
}

# K3: only Chef changes roles, and the new role must be a valid one
valid_roles := {"Customer", "Employee", "Chef"}

allow if {
    input.resource.type == "user_role"
    input.action == "update"
    input.subject.role == "Chef"
    input.resource.new_role in valid_roles
}

# K4: a user edits only their own profile and never identity or role fields
touches_identity if {
    some f in input.resource.fields
    f in {"username", "role"}
}

allow if {
    input.resource.type == "profile"
    input.action == "update"
    input.subject.username == input.resource.owner
    not touches_identity
}

# K5: a coupon can be applied once, and only a few times per hour
allow if {
    input.resource.type == "coupon"
    input.action == "apply"
    input.context.coupon_used == false
    input.context.apply_count_last_hour < 5
}

# K6: public password endpoints are rate limited
allow if {
    input.resource.type == "password_reset"
    input.action == "request"
    input.context.requests_last_minute < 5
}

# K7: admin endpoints are for Chef only
allow if {
    input.resource.type == "admin_stats"
    input.action == "read"
    input.subject.role == "Chef"
}

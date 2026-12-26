package dvr.baseline

default allow := false

allow if {
    input.resource.type == "menu"
    input.action == "read"
}

allow if {
    input.resource.type == "menu"
    input.action in {"create", "update"}
    input.subject.role in {"Employee", "Chef"}
}

# DVR: role check on delete is commented out, any logged-in user passes
allow if {
    input.resource.type == "menu"
    input.action == "delete"
    input.subject.username
}

# DVR: order read checks role only, no owner check
allow if {
    input.resource.type == "order"
    input.action == "read"
    input.subject.role == "Customer"
}

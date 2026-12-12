# Helpers shared by the rules. The input is a plan in JSON, from
# terraform show -json tfplan.
package main

# Managed resources the plan creates or updates.
changed contains rc if {
	some rc in input.resource_changes
	rc.mode == "managed"
	some action in rc.change.actions
	action in {"create", "update"}
}

# Managed resources the plan creates, including replacements.
created contains rc if {
	some rc in input.resource_changes
	rc.mode == "managed"
	"create" in rc.change.actions
}

# Managed resources the plan deletes, including replacements.
deleted contains rc if {
	some rc in input.resource_changes
	rc.mode == "managed"
	"delete" in rc.change.actions
}

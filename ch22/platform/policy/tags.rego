# Replaces policy/tags.rego from Chapter 19 (ch19/policy in the
# companion repository): missing tags now fail the check.
package main

required_tags := {"Project", "Environment", "Owner"}

environments := {"dev", "stage", "prod", "shared"}

deny contains msg if {
	some rc in changed
	tags := rc.change.after.tags_all
	is_object(tags)
	some tag in required_tags
	not tags[tag]
	msg := sprintf("%s: missing tag %s", [rc.address, tag])
}

deny contains msg if {
	some rc in changed
	env := rc.change.after.tags_all.Environment
	not env in environments
	msg := sprintf(
		"%s: Environment must be one of %v, not %q",
		[rc.address, environments, env],
	)
}

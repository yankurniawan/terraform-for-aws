package main

required_tags := {"Project", "Owner"}

# A warning for now, while teams add the Owner tag. Warnings print,
# but don't fail the check unless conftest runs with --fail-on-warn.
warn contains msg if {
	some rc in changed
	tags := rc.change.after.tags_all
	is_object(tags)
	some tag in required_tags
	not tags[tag]
	msg := sprintf("%s: missing tag %s", [rc.address, tag])
}

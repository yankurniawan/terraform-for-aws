# Replaces the two tag tests in Chapter 19's policy/policy_test.rego.
package main

tagged(tags) := {"resource_changes": [{
	"address": "aws_sns_topic.test",
	"mode": "managed",
	"type": "aws_sns_topic",
	"change": {"actions": ["create"], "after": {"tags_all": tags}},
}]}

good_tags := {"Project": "shop", "Environment": "dev", "Owner": "payments"}

test_fully_tagged_is_allowed if {
	count(deny) == 0 with input as tagged(good_tags)
}

test_missing_owner_is_denied if {
	tags := object.remove(good_tags, ["Owner"])
	deny == {"aws_sns_topic.test: missing tag Owner"} with input as tagged(tags)
}

test_unknown_environment_is_denied if {
	tags := object.union(good_tags, {"Environment": "production"})
	count(deny) == 1 with input as tagged(tags)
}

test_resource_without_tags_is_ignored if {
	p := {"resource_changes": [{
		"address": "aws_iam_role_policy.test",
		"mode": "managed",
		"type": "aws_iam_role_policy",
		"change": {"actions": ["create"], "after": {"name": "x"}},
	}]}
	count(deny) == 0 with input as p
}

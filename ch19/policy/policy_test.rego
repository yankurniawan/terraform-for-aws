package main

# A plan with one resource change, for the tests below.
plan_with(type, actions, after) := {"resource_changes": [{
	"address": sprintf("%s.test", [type]),
	"mode": "managed",
	"type": type,
	"change": {"actions": actions, "after": after},
}]}

# ----- Encryption

test_unencrypted_cluster_is_denied if {
	p := plan_with("aws_rds_cluster", ["create"], {"storage_encrypted": false})
	count(deny) == 1 with input as p
}

test_missing_storage_encrypted_is_denied if {
	p := plan_with("aws_db_instance", ["create"], {})
	count(deny) == 1 with input as p
}

test_encrypted_cluster_is_allowed if {
	p := plan_with("aws_rds_cluster", ["create"], {"storage_encrypted": true})
	count(deny) == 0 with input as p
}

test_update_to_an_old_unencrypted_cluster_is_allowed if {
	p := plan_with("aws_rds_cluster", ["update"], {"storage_encrypted": false})
	count(deny) == 0 with input as p
}

test_queue_with_kms_key_is_allowed if {
	after := {"sqs_managed_sse_enabled": false, "kms_master_key_id": "alias/q"}
	p := plan_with("aws_sqs_queue", ["create"], after)
	count(deny) == 0 with input as p
}

test_queue_with_default_encryption_is_allowed if {
	p := plan_with("aws_sqs_queue", ["create"], {})
	count(deny) == 0 with input as p
}

test_turning_off_queue_encryption_is_denied if {
	p := plan_with("aws_sqs_queue", ["update"], {"sqs_managed_sse_enabled": false})
	count(deny) == 1 with input as p
}

test_queue_with_encryption_off_is_denied if {
	p := plan_with("aws_sqs_queue", ["create"], {"sqs_managed_sse_enabled": false})
	count(deny) == 1 with input as p
}

test_unencrypted_volume_is_denied if {
	p := plan_with("aws_ebs_volume", ["create"], {"encrypted": false})
	count(deny) == 1 with input as p
}

test_encrypted_volume_is_allowed if {
	p := plan_with("aws_ebs_volume", ["create"], {"encrypted": true})
	count(deny) == 0 with input as p
}

# ----- Network

test_ssh_from_internet_is_denied if {
	after := {
		"cidr_ipv4": "0.0.0.0/0", "ip_protocol": "tcp",
		"from_port": 22, "to_port": 22,
	}
	p := plan_with("aws_vpc_security_group_ingress_rule", ["create"], after)
	count(deny) == 1 with input as p
}

test_port_range_covering_rdp_is_denied if {
	after := {
		"cidr_ipv6": "::/0", "ip_protocol": "tcp",
		"from_port": 3000, "to_port": 4000,
	}
	p := plan_with("aws_vpc_security_group_ingress_rule", ["create"], after)
	count(deny) == 1 with input as p
}

test_all_traffic_from_internet_is_denied if {
	after := {"cidr_ipv4": "0.0.0.0/0", "ip_protocol": "-1"}
	p := plan_with("aws_vpc_security_group_ingress_rule", ["create"], after)
	count(deny) == 1 with input as p
}

test_udp_on_port_22_is_allowed if {
	after := {
		"cidr_ipv4": "0.0.0.0/0", "ip_protocol": "udp",
		"from_port": 22, "to_port": 22,
	}
	p := plan_with("aws_vpc_security_group_ingress_rule", ["create"], after)
	count(deny) == 0 with input as p
}

test_https_from_internet_is_allowed if {
	after := {
		"cidr_ipv4": "0.0.0.0/0", "ip_protocol": "tcp",
		"from_port": 443, "to_port": 443,
	}
	p := plan_with("aws_vpc_security_group_ingress_rule", ["create"], after)
	count(deny) == 0 with input as p
}

# ----- Deletion

# The policy check passes the stack's directory, as data.context.stack.
dev := {"stack": "ch15/live/dev/app"}

prod := {"stack": "ch15/live/prod/app"}

test_bucket_replacement_is_denied if {
	p := plan_with("aws_s3_bucket", ["delete", "create"], {})
	count(deny) == 1 with input as p
		with data.context as dev
		with data.exceptions.allow_delete as []
}

test_approved_bucket_deletion_is_allowed if {
	p := plan_with("aws_s3_bucket", ["delete"], null)
	ok := ["ch15/live/dev/app:aws_s3_bucket.test"]
	count(deny) == 0 with input as p
		with data.context as dev
		with data.exceptions.allow_delete as ok
}

test_approval_in_dev_does_not_cover_prod if {
	p := plan_with("aws_s3_bucket", ["delete"], null)
	ok := ["ch15/live/dev/app:aws_s3_bucket.test"]
	count(deny) == 1 with input as p
		with data.context as prod
		with data.exceptions.allow_delete as ok
}

# ----- Tags

test_missing_owner_tag_warns if {
	after := {"tags_all": {"Project": "shop"}}
	p := plan_with("aws_sns_topic", ["create"], after)
	warn == {"aws_sns_topic.test: missing tag Owner"} with input as p
}

test_resource_with_both_tags_does_not_warn if {
	after := {"tags_all": {"Project": "shop", "Owner": "orders-team"}}
	p := plan_with("aws_sns_topic", ["create"], after)
	count(warn) == 0 with input as p
}

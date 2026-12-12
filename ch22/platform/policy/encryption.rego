package main

# Database and volume encryption can only be chosen when the resource
# is created, so those rules check new resources, not updates.

# Databases must encrypt their storage. For RDS, a missing value
# counts as false, because AWS creates the storage unencrypted.
# Read replicas and restores from an encrypted snapshot inherit
# encryption and often leave it unset, so this denies them too:
# set storage_encrypted = true on them explicitly.
deny contains msg if {
	some rc in created
	rc.type in {"aws_db_instance", "aws_rds_cluster"}
	not rc.change.after.storage_encrypted
	msg := sprintf("%s: storage_encrypted must be true", [rc.address])
}

# Volumes must say encrypted = true, even in accounts that encrypt
# by default: the policy can't see the account's setting.
deny contains msg if {
	some rc in created
	rc.type == "aws_ebs_volume"
	not rc.change.after.encrypted
	msg := sprintf("%s: encrypted must be true", [rc.address])
}

# Queues may leave encryption to AWS, which uses SQS managed keys by
# default; they only fail if they turn it off without a KMS key. A
# queue's encryption can be turned off later, so this checks updates too.
deny contains msg if {
	some rc in changed
	rc.type == "aws_sqs_queue"
	rc.change.after.sqs_managed_sse_enabled == false
	not rc.change.after.kms_master_key_id
	msg := sprintf("%s: queue must be encrypted", [rc.address])
}

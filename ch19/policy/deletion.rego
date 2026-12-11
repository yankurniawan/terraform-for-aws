package main

# Resources that hold data. Deleting or replacing one needs approval.
stateful := {
	"aws_db_instance",
	"aws_dynamodb_table",
	"aws_efs_file_system",
	"aws_kms_key",
	"aws_rds_cluster",
	"aws_s3_bucket",
}

# Approved deletions come from policy-exceptions.yaml, as STACK:ADDRESS,
# so an approval for one environment doesn't cover the others. The
# policy check passes the stack's directory as data.context.stack.
approved(address) if {
	key := sprintf("%s:%s", [data.context.stack, address])
	key in data.exceptions.allow_delete
}

deny contains msg if {
	some rc in deleted
	rc.type in stateful
	not approved(rc.address)
	msg := sprintf(
		"%s: plan deletes or replaces this %s; see policy-exceptions.yaml",
		[rc.address, rc.type],
	)
}

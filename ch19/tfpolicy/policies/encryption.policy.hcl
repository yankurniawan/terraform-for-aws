# The database encryption rule from policy/encryption.rego, written
# for Terraform policy. Needs Terraform 1.17 or HCP Terraform.
policy {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}

resource_policy "aws_rds_cluster" "storage_encrypted" {
  # Only new databases: encryption can only be chosen at creation.
  operations        = ["create"]
  enforcement_level = "mandatory"

  enforce {
    condition     = attrs.storage_encrypted == true
    error_message = "Aurora clusters must set storage_encrypted = true."
  }
}

resource_policy "aws_db_instance" "storage_encrypted" {
  # Only new databases: encryption can only be chosen at creation.
  operations        = ["create"]
  enforcement_level = "mandatory"

  enforce {
    condition     = attrs.storage_encrypted == true
    error_message = "RDS instances must set storage_encrypted = true."
  }
}

# Gives each integration test run names of its own, so a run that was
# killed and left resources behind doesn't break the next one.
terraform {
  required_version = ">= 1.11"

  required_providers {
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

resource "random_id" "suffix" {
  byte_length = 3
}

output "suffix" {
  description = "Six hex characters, different for every run."
  value       = random_id.suffix.hex
}

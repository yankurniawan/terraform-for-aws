# Integration tests: real resources in a real account. The network has no
# NAT gateway, so this costs nothing, but it needs AWS credentials.
# In their own directory, so a plain terraform test never runs them.
# Run with: terraform test -test-directory=tests/integration
provider "aws" {
  region = "ap-southeast-2"
}

variables {
  cidr_block = "10.199.0.0/16"
}

# A random suffix, so names never clash with a killed run's leftovers.
run "setup" {
  module {
    source = "./tests/setup"
  }
}

run "create_network" {
  command = apply

  variables {
    name           = "tfaws-inttest-${run.setup.suffix}"
    parameter_path = "/tfaws/inttest-${run.setup.suffix}/network"
  }

  assert {
    condition     = startswith(output.vpc_id, "vpc-")
    error_message = "Expected a real VPC ID."
  }
}

# A helper module reads the parameters back, as another stack would.
run "parameters_can_be_read" {
  command = apply

  module {
    source = "./tests/read-parameters"
  }

  variables {
    parameter_path = run.create_network.parameter_path
  }

  assert {
    condition     = output.vpc_id == run.create_network.vpc_id
    error_message = "The published VPC ID doesn't match the VPC."
  }

  assert {
    condition     = length(output.private_subnet_ids) == 2
    error_message = "Expected two published private subnets."
  }
}

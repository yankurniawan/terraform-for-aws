# Unit tests: a mocked AWS provider, so no credentials and no cost.
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["ap-southeast-2a", "ap-southeast-2b", "ap-southeast-2c"]
    }
  }

  # A fixed VPC ID, and a published parameter that matches it, so the
  # module's check block passes in apply runs.
  mock_resource "aws_vpc" {
    defaults = {
      id = "vpc-0123456789abcdef0"
    }
  }

  mock_data "aws_ssm_parameter" {
    defaults = {
      insecure_value = "vpc-0123456789abcdef0"
    }
  }
}

variables {
  name           = "tfaws-test"
  cidr_block     = "10.110.0.0/16"
  parameter_path = "/tfaws/test/network"
}

run "two_azs_by_default" {
  command = plan

  # The module's check block can't be evaluated in a plan that creates the
  # VPC, which is an error in tests unless the check is listed here.
  expect_failures = [check.published_vpc_id]

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "Expected two public subnets by default."
  }

  assert {
    condition     = length(aws_subnet.private) == 2
    error_message = "Expected two private subnets by default."
  }
}

run "subnet_ranges_follow_the_plan" {
  command = plan

  variables {
    az_count = 3
  }

  expect_failures = [check.published_vpc_id]

  assert {
    condition = (
      aws_subnet.public[*].cidr_block
      == ["10.110.0.0/24", "10.110.1.0/24", "10.110.2.0/24"]
    )
    error_message = "Public subnets should be the first three /24s."
  }

  assert {
    condition = (
      aws_subnet.private[*].cidr_block
      == ["10.110.16.0/20", "10.110.32.0/20", "10.110.48.0/20"]
    )
    error_message = "Private subnets should start at 10.110.16.0/20."
  }
}

run "subnets_spread_across_azs" {
  # apply with a mocked provider: computed values are filled with fake data.
  command = apply

  assert {
    condition = (
      aws_subnet.private[*].availability_zone
      == ["ap-southeast-2a", "ap-southeast-2b"]
    )
    error_message = "Private subnets should be in the first two AZs."
  }

  assert {
    condition     = output.parameter_path == "/tfaws/test/network"
    error_message = "The module should report where it published the IDs."
  }

  # Only known after apply: the ID comes from the mock_resource block.
  assert {
    condition     = output.vpc_id == "vpc-0123456789abcdef0"
    error_message = "The VPC ID should come from the mocked apply."
  }
}

run "rejects_a_cidr_that_is_not_a_16" {
  command = plan

  variables {
    cidr_block = "10.110.0.0/20"
  }

  expect_failures = [var.cidr_block]
}

run "rejects_more_than_three_azs" {
  command = plan

  variables {
    az_count = 4
  }

  expect_failures = [var.az_count]
}

run "fails_in_a_region_with_too_few_azs" {
  command = plan

  override_data {
    target = data.aws_availability_zones.available
    values = {
      names = ["ap-southeast-2a"]
    }
  }

  expect_failures = [data.aws_availability_zones.available]
}

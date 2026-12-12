# Run from modules/network: terraform test
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["ap-southeast-2a", "ap-southeast-2b", "ap-southeast-2c"]
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "ap-southeast-2"
    }
  }
}

variables {
  name           = "shop-test"
  cidr_block     = "10.30.0.0/16"
  parameter_path = "/shop/test/network"
}

run "single_nat_gateway_by_default" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.single) == 1
    error_message = "Expected one zonal NAT gateway."
  }

  assert {
    condition     = length(aws_nat_gateway.regional) == 0
    error_message = "Expected no regional NAT gateway."
  }
}

run "regional_nat_gateway" {
  command = plan

  variables {
    nat_mode = "regional"
    az_count = 3
  }

  assert {
    condition     = length(aws_nat_gateway.regional) == 1
    error_message = "Expected one regional NAT gateway."
  }

  assert {
    condition     = length(aws_eip.nat) == 0
    error_message = "A regional NAT gateway manages its own addresses."
  }
}

run "no_nat_means_no_default_route" {
  command = plan

  variables {
    nat_mode = "none"
  }

  assert {
    condition     = length(aws_route.private_internet) == 0
    error_message = "Private subnets shouldn't reach the internet."
  }
}

run "database_subnets_are_separate" {
  command = plan

  assert {
    condition = alltrue([
      for s in aws_subnet.database :
      tonumber(split(".", s.cidr_block)[2]) >= 200
    ])
    error_message = "Database subnets should be 10.30.200.0/24 and up."
  }
}

run "rejects_unknown_nat_mode" {
  command = plan

  variables {
    nat_mode = "per-az"
  }

  expect_failures = [var.nat_mode]
}

terraform {
  required_version = ">= 1.12"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.24"
    }
  }

  backend "local" {
    path = "../payments.tfstate"
  }
}

provider "aws" {
  region = "ap-southeast-2"

  default_tags {
    tags = {
      Project   = "terraform-for-aws"
      Chapter   = "20"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

locals {
  queue_base = join("/", [
    "https://sqs.${data.aws_region.current.region}.amazonaws.com",
    data.aws_caller_identity.current.account_id,
  ])
}

module "payments_queue" {
  source = "../modules/queue"
  name   = "tfaws-ch20-payments"
}

# Adopt the queues the orders stack let go of.
import {
  to = module.payments_queue.aws_sqs_queue.main
  identity = {
    url = "${local.queue_base}/tfaws-ch20-payments"
  }
}

import {
  to = module.payments_queue.aws_sqs_queue.dlq
  identity = {
    url = "${local.queue_base}/tfaws-ch20-payments-dlq"
  }
}

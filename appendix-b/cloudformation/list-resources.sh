#!/usr/bin/env bash
# Print each resource in a stack: logical ID, type and physical ID.
# The physical ID is what Terraform's import blocks need.
set -euo pipefail

aws cloudformation describe-stack-resources \
  --stack-name "${1:?Usage: list-resources.sh STACK}" \
  --query 'StackResources[].[LogicalResourceId,ResourceType,PhysicalResourceId]' \
  --output table

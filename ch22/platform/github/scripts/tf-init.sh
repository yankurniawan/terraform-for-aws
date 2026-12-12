#!/usr/bin/env bash
# Initialise the stack in the current directory against the state bucket.
set -euo pipefail

terraform init -input=false -lockfile=readonly \
  -backend-config="bucket=${STATE_BUCKET:?Set the STATE_BUCKET variable}" \
  -backend-config="region=${AWS_REGION:?}" \
  -backend-config="use_lockfile=true" \
  -backend-config="encrypt=true"

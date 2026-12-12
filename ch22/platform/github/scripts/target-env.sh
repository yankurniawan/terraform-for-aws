#!/usr/bin/env bash
# Print the GitHub environment, the directory under live that a branch
# deploys, and the suffix of its per-account variables, such as
# PLAN_ROLE_ARN_DEV, as GitHub Actions outputs.
#
# Usage: target-env.sh BRANCH
set -euo pipefail

case "${1:?Usage: target-env.sh BRANCH}" in
  dev)   echo "environment=dev"; echo "env_dir=dev"; echo "suffix=DEV" ;;
  stage)
    echo "environment=stage"; echo "env_dir=stage"; echo "suffix=STAGE" ;;
  main)
    echo "environment=production"; echo "env_dir=prod"; echo "suffix=PROD" ;;
  *)
    echo "::error::Branch $1 doesn't deploy to any environment" >&2
    exit 1
    ;;
esac

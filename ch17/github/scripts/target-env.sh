#!/usr/bin/env bash
# Print the GitHub environment and the directory under ch15/live that a
# branch deploys, as GitHub Actions outputs.
#
# Usage: target-env.sh BRANCH
set -euo pipefail

case "${1:?Usage: target-env.sh BRANCH}" in
  dev)   echo "environment=dev";        echo "env_dir=dev" ;;
  stage) echo "environment=stage";      echo "env_dir=stage" ;;
  main)  echo "environment=production"; echo "env_dir=prod" ;;
  *)
    echo "::error::Branch $1 doesn't deploy to any environment" >&2
    exit 1
    ;;
esac

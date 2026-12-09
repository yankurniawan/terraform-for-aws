#!/usr/bin/env bash
# Print the stacks of one environment affected by the changes since BASE,
# in the order they must be applied, as a GitHub Actions output:
#   stacks=["ch15/live/dev/network","ch15/live/dev/app"]
#
# Usage: changed-stacks.sh BASE ENV_DIR
set -euo pipefail

base="${1:-}"
env_dir="${2:?Usage: changed-stacks.sh BASE ENV_DIR}"
live="${LIVE_DIR:-ch15/live}"
modules="${MODULES_DIR:-ch15/modules}"
layers=(network app) # apply order: lowest layer first

# A new branch has no previous commit to compare with, so plan everything.
all=false
if [[ -z "$base" || "$base" =~ ^0+$ ]]; then
  all=true
  changed=""
else
  changed=$(git diff --name-only "$base" HEAD)
fi

# A module change can affect every stack that uses it, and so can a
# change to the pipeline itself, such as a new Terraform version.
if grep -qE "^(${modules}/|\.github/(workflows/terraform\.yml|actions/|scripts/))" \
  <<<"$changed"; then
  all=true
fi

stacks=()
for layer in "${layers[@]}"; do
  dir="${live}/${env_dir}/${layer}"
  [[ -d "$dir" ]] || continue
  if $all || grep -q "^${dir}/" <<<"$changed"; then
    stacks+=("$dir")
  fi
done

echo "stacks=$(jq -cn '$ARGS.positional' --args "${stacks[@]}")"

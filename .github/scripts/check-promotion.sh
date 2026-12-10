#!/usr/bin/env bash
# Fail unless a pull request from HEAD into BASE follows the promotion
# path: feature branches into dev, dev into stage, stage into main.
# Back-merges from a higher branch, and hotfix/* branches into main,
# are allowed too.
#
# Usage: check-promotion.sh BASE HEAD
set -euo pipefail

base="${1:?}" head="${2:?}"

case "$base:$head" in
  dev:*) ;;                       # features, and back-merges
  stage:dev | stage:main) ;;      # promotion, and back-merges
  main:stage | main:hotfix/*) ;;  # promotion, and hotfixes
  *)
    echo "::error::Pull requests into $base can't come from $head." \
      "Promote dev -> stage -> main." >&2
    exit 1
    ;;
esac
echo "$head -> $base is allowed."

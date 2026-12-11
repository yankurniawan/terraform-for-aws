#!/usr/bin/env bash
# Create log groups by hand, the way an account without Terraform
# fills up. Run once, before the exercise.
set -euo pipefail

for name in orders payments shipping; do
  aws logs create-log-group --log-group-name "/tfaws/old/$name"
done

# One of them got a retention period; the others never expire.
aws logs put-retention-policy \
  --log-group-name /tfaws/old/orders --retention-in-days 14

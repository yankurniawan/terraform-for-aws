#!/usr/bin/env bash
# Plan the stack in the current directory and report drift.
#
# Exit codes: 0 no changes, 2 drift or unapplied changes, 1 error.
# Writes a Markdown summary to drift.md, and the full plan to plan.txt.
set -uo pipefail

# A refresh-only plan reports every change made outside Terraform,
# including ones a normal plan has nothing to do about, such as a rule
# added by hand. For a normal plan, those alone mean "no changes".
terraform plan -refresh-only -input=false -no-color -lock=false \
  -detailed-exitcode -out=refresh.tfplan > refresh.log 2>&1
refresh=$?

# A normal plan reports what Terraform would do now to match the code.
terraform plan -input=false -no-color -lock=false \
  -detailed-exitcode -out=tfplan > plan.log 2>&1
plan=$?

if [ "$refresh" -eq 1 ] || [ "$plan" -eq 1 ]; then
  cat refresh.log plan.log
  exit 1
fi

terraform show -json refresh.tfplan > refresh.json
terraform show -json tfplan > tfplan.json

# Changes made outside Terraform since the last apply. The refresh-only
# plan's exit code can't tell us: it's 2 even with no drift in a stack
# whose variables have validation rules, so read the plan instead.
drift=$(jq -r '.resource_drift[]?
  | "- `\(.address)`: \(.change.actions | join(", "))"' refresh.json)

# What the plan would do now, to match the code: resources, and
# outputs added or changed in the code but not yet applied.
planned=$(jq -r '
  (.resource_changes[]?
    | select(.change.actions != ["no-op"])
    | "- `\(.address)`: \(.change.actions | join(", "))"),
  (.output_changes // {} | to_entries[]
    | select(.value.actions != ["no-op"])
    | "- output `\(.key)`: \(.value.actions | join(", "))")' tfplan.json)

if [ -z "$drift" ] && [ "$plan" -eq 0 ]; then
  echo "No drift."
  exit 0
fi

# No resource changed outside Terraform, so the code has changes that
# were never applied.
if [ -z "$drift" ]; then
  drift="- nothing; the code has changes that aren't applied"
fi

{
  echo "Changed outside Terraform:"
  echo
  echo "$drift"
  echo
  echo "Terraform would:"
  echo
  echo "${planned:-- nothing}"
} > drift.md

# The full plan holds attribute values, so it doesn't go in the issue.
terraform show -no-color tfplan > plan.txt

cat drift.md
exit 2

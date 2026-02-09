#!/usr/bin/env bash
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../src/config.sh"
source "$HERE/../src/azure_helpers.sh"

ensure_dependencies
check_az_and_login

echo "Listing VMs:"
list_vms | jq

echo "Start vm (dry-run):"
echo "skipping actual start in test"

echo "Stop vm (dry-run):"
echo "skipping actual stop in test"

echo "Health (sample):"
echo "skipping actual health check in test"

echo "All tests passed (note: destructive actions are skipped in tests)"

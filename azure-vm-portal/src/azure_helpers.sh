#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/config.sh"

list_vms() {
  az vm list -d --query "[].{resourceGroup:resourceGroup,name:name,location:location,powerState:powerState,publicIps:publicIps}" -o json
}

start_vm() {
  local rg="$1"; local name="$2"
  az vm start -g "$rg" -n "$name"
}

stop_vm() {
  local rg="$1"; local name="$2"
  az vm stop -g "$rg" -n "$name"
}

deallocate_vm() {
  local rg="$1"; local name="$2"
  az vm deallocate -g "$rg" -n "$name"
}

restart_vm() {
  local rg="$1"; local name="$2"
  az vm restart -g "$rg" -n "$name"
}

show_vm() {
  local rg="$1"; local name="$2"
  az vm show -g "$rg" -n "$name" -o json
}

delete_vm() {
  local rg="$1"; local name="$2"
  az vm delete -g "$rg" -n "$name" --yes
}

vm_health() {
  local rg="$1"; local name="$2"
  az vm get-instance-view -g "$rg" -n "$name" -o json
}

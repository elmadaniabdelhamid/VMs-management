#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"
source "$SCRIPT_DIR/azure_helpers.sh"

usage() {
  cat <<EOF
Usage: $0 [--mock]
  --mock   Run in mock mode (no real Azure calls)
EOF
}

ensure_dependencies
check_az_and_login

declare -a VM_RGS VM_NAMES

load_vms() {
  VM_RGS=()
  VM_NAMES=()
  local i=1
  while IFS= read -r line; do
    rg=$(echo "$line" | jq -r '.resourceGroup')
    name=$(echo "$line" | jq -r '.name')
    state=$(echo "$line" | jq -r '.powerState')
    [[ "$state" == "null" ]] && state="Unknown"
    printf "${BOLDGREEN}%d${RESET}- %s/%s - ${YELLOW}%s${RESET}\n" "$i" "$rg" "$name" "$state"
    VM_RGS[$i]="$rg"
    VM_NAMES[$i]="$name"
    ((i++))
  done < <(list_vms | jq -c '.[]')
  echo -e "${BOLDGREEN}0${RESET}- Back to Main Menu"
}
  echo -e "${BOLDGREEN}0${RESET}- Back to Main Menu"
}

select_vm_prompt() {
  read -p "Enter instance number: " num
  [[ "$num" == "0" ]] && return 1
  id_rg="${VM_RGS[$num]}"
  id_name="${VM_NAMES[$num]}"
  if [ -z "$id_rg" ] || [ -z "$id_name" ]; then
    echo -e "${BOLDRED}Invalid number!${RESET}"; sleep 1; return 1
  fi
  return 0
}

start_instance() {
  clear; echo -e "${BOLDCYAN}Start Azure VM:${RESET}"
  load_vms
  select_vm_prompt || return
  start_vm "$id_rg" "$id_name"
  echo "Started"
  read -p "Press Enter to continue..."
}

stop_instance() {
  clear; echo -e "${BOLDCYAN}Stop Azure VM:${RESET}"
  load_vms
  select_vm_prompt || return
  stop_vm "$id_rg" "$id_name"
  echo "Stopped (requested)"
  read -p "Press Enter to continue..."
}

deallocate_instance() {
  clear; echo -e "${BOLDCYAN}Deallocate Azure VM:${RESET}"
  load_vms
  select_vm_prompt || return
  deallocate_vm "$id_rg" "$id_name"
  echo "Deallocated (requested)"
  read -p "Press Enter to continue..."
}

restart_instance() {
  clear; echo -e "${BOLDCYAN}Restart Azure VM:${RESET}"
  load_vms
  select_vm_prompt || return
  restart_vm "$id_rg" "$id_name"
  echo "Restarted (requested)"
  read -p "Press Enter to continue..."
}

view_instance_details() {
  clear; echo -e "${BOLDCYAN}VM Details:${RESET}"
  load_vms
  select_vm_prompt || return
  show_vm "$id_rg" "$id_name" | jq
  read -p "Press Enter to continue..."
}

terminate_instance() {
  clear; echo -e "${BOLDCYAN}Delete VM:${RESET}"
  load_vms
  select_vm_prompt || return
  read -p "Type YES to permanently delete $id_rg/$id_name: " confirm
  if [ "$confirm" == "YES" ]; then
    delete_vm "$id_rg" "$id_name"
    echo "Deletion requested"
  else
    echo "Aborted"
  fi
  read -p "Press Enter to continue..."
}

check_health() {
  clear; echo -e "${BOLDCYAN}VM Health:${RESET}"
  load_vms
  select_vm_prompt || return
  vm_health "$id_rg" "$id_name" | jq
  read -p "Press Enter to continue..."
}

main_menu() {
  while true; do
    clear
    print_header "Azure VM Management Portal"
    cat <<MENU

1) List VMs
2) Start VM
3) Stop VM
4) Deallocate VM
5) Restart VM
6) View VM Details
7) Delete VM
8) Check VM Health
0) Exit

MENU
    read -p "Choose an option: " opt
    case "$opt" in
      1) clear; list_vms | jq -r '.[] | "\(.resourceGroup)/\(.name) - \(.powerState) - PublicIP:\(.publicIps)"' ; read -p "Press Enter...";;
      2) start_instance;;
      3) stop_instance;;
      4) deallocate_instance;;
      5) restart_instance;;
      6) view_instance_details;;
      7) terminate_instance;;
      8) check_health;;
      0) echo "Goodbye"; exit 0;;
      *) echo "Invalid"; sleep 1;;
    esac
  done
}

main_menu

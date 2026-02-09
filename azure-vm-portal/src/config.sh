#!/usr/bin/env bash

# Default configuration and colors
DEFAULT_SUBSCRIPTION=""
DEFAULT_RG=""
DEFAULT_LOCATION="eastus"

RED="31"
GREEN="32"
CYAN="36"
BOLDRED="\e[1;${RED}m"
BOLDGREEN="\e[1;${GREEN}m"
BOLDCYAN="\e[1;${CYAN}m"
YELLOW="\e[33m"
RESET="\e[0m"

MOCK_MODE=0

USE_JQ=0

ensure_dependencies() {
  # detect jq
  if command -v jq >/dev/null 2>&1; then
    USE_JQ=1
  else
    USE_JQ=0
  fi

  if [ "$USE_JQ" -eq 0 ]; then
    echo -e "${BOLDRED}Required dependency 'jq' is not installed. Install it and re-run.${RESET}"
    echo "Install on Windows (Git Bash): scoop install jq  OR choco install jq; on Debian/Ubuntu: sudo apt-get install -y jq"
    return 1
  fi

  return 0
}

print_header() {
  echo -e "${BOLDCYAN}$1${RESET}"
}

check_az_and_login() {
  if ! command -v az >/dev/null 2>&1; then
    echo -e "${BOLDRED}az CLI not found. Install az or use Azure Cloud Shell.${RESET}"
    return 1
  fi

  if ! az account show >/dev/null 2>&1; then
    echo -e "${BOLDRED}Not logged in to Azure. Run: az login (or az login --use-device-code).${RESET}"
    return 2
  fi

  return 0
}

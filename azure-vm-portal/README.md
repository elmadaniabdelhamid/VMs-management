# Azure VM Management Portal (Bash)

Interactive Bash CLI to manage Azure Virtual Machines using the Azure CLI (`az`).

This project is a port of an EC2 management portal to Azure and includes a mock mode so you can develop without an Azure account.

See `src/azure-vm-portal.sh` to run the interactive menu.

Prerequisites
- Bash (Git Bash, WSL, or Cloud Shell)
- Azure CLI (`az`) for real mode (mock mode doesn't require it)
- jq (optional) for advanced parsing

Run (mock mode):

```bash
cd "c:/Users/Dell/Documents/CloudProjects/VMs management/azure-vm-portal"
chmod +x src/*.sh
src/azure-vm-portal.sh --mock
```

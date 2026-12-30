#!/usr/bin/env bash
# run a PowerShell file on win-client: vmps.sh file.ps1 [param=value ...]
. "$(dirname "$0")/env.sh"; f=$1; shift; a=(); [ $# -gt 0 ] && a=(--parameters "$@")
az vm run-command invoke -g $RG -n $VM --command-id RunPowerShellScript --scripts @"$f" ${a[@]+"${a[@]}"} --query 'value[].message' -o tsv

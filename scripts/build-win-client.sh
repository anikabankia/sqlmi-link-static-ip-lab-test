#!/usr/bin/env bash
cd "$(dirname "$0")/.."; . scripts/env.sh
SN=$(az network vnet list -g $RG --query "[?name=='vnet-client'].subnets[0].id" -o tsv)
az vm create -g $RG -n $VM -l $LOC --image MicrosoftSQLServer:sql2025-ws2025:stddev-gen2:latest --size Standard_D4s_v5 --admin-username azureuser --admin-password "$PW" --subnet "$SN" --nsg "" --public-ip-address "" --private-ip-address $SQLIP --storage-sku Premium_LRS --tags purpose=haproxy-howto-test --query powerState -o tsv
scripts/vmps.sh scripts/bootstrap-sql2025.ps1 SqlUser=labadmin "SqlPassword=$PW" > results/bootstrap.txt 2>&1
scripts/vmps.sh scripts/06-download-root-cas.ps1 > results/cas.txt 2>&1
scripts/sql.sh secrets/prepare.sql > results/prepare.txt 2>&1; echo WINCLIENT_DONE

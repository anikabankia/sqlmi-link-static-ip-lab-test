#!/usr/bin/env bash
# run.sh <tag> <n> : create link n, watch SQL Server's real connections, poll up to 6 min. Evidence: results/<tag>-*.txt
cd "$(dirname "$0")/.."; . scripts/env.sh; t=$1 n=$2; L=results/$t-timeline.txt
st() { scripts/link.sh get $n 2>/dev/null | jq -rc '.properties.databases[0]|[.replicaState,.connectedState,.synchronizationHealth]|map(.//"-")|join(" / ")' 2>/dev/null || echo "link not found"; }
az network nsg rule list -g $RG --nsg-name nsg-client --query '[].[priority,name,direction,access]' -o tsv > results/$t-nsg.txt
scripts/vmps.sh scripts/86-fast-ports.ps1 "Targets=LB-proxy=$LBIP;MI-VNet-local=10.0.4.9" "Ports=1433;5022" > results/$t-ports.txt 2>&1
echo "$(date -u +%T) PUT link $n" > $L; scripts/link.sh put $n > results/$t-put.txt 2>&1 || cat results/$t-put.txt >> $L
scripts/vmps.sh scripts/87-watch-conns.ps1 Seconds=60 > results/$t-conns.txt 2>&1 &
for i in $(seq 1 36); do sleep 9; s=$(st); echo "$(date -u +%T) $s" >> $L; case "$s" in *" / CONNECTED / HEALTHY"*) break;; "link not found") [ $i -gt 3 ] && break;; esac; done; wait
az monitor activity-log list -g $RG --offset 12m --query "[?contains(resourceId,'HowtoDB$n') && status.value=='Failed'].properties.statusMessage" -o tsv | head -1 | cut -c1-700 > results/$t-error.txt
echo "=== $t"; cat results/$t-ports.txt results/$t-conns.txt | grep -v '^\s*$'; uniq -f1 $L; cat results/$t-error.txt

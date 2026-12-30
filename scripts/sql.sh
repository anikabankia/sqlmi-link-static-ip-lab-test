#!/usr/bin/env bash
# run T-SQL (a file or - for stdin) on win-client's SQL Server
. "$(dirname "$0")/env.sh"; b=$(cat "$1" | gzip -9 | base64 | tr -d '\n'); t=$(mktemp).ps1
cat > $t <<P
\$i=New-Object IO.MemoryStream(,[Convert]::FromBase64String('$b')); \$g=New-Object IO.Compression.GZipStream(\$i,[IO.Compression.CompressionMode]::Decompress); \$o=New-Object IO.MemoryStream; \$g.CopyTo(\$o)
New-Item -ItemType Directory -Force C:\\lab | Out-Null; [IO.File]::WriteAllBytes('C:\\lab\\q.sql',\$o.ToArray()); cmd /c 'sqlcmd -S . -E -C -W -s "|" -I -i C:\\lab\\q.sql 2>&1'
P
az vm run-command invoke -g $RG -n $VM --command-id RunPowerShellScript --scripts @$t --query 'value[].message' -o tsv; rm -f $t

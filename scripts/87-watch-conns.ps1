param([int]$Seconds = 60)
# Poll sqlservr's outbound TCP connections every 250 ms; SynSent = tried but no answer (e.g. blocked by the NSG)
$id = (Get-Process sqlservr).Id; $seen = @{}; $end = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $end) {
  Get-NetTCPConnection -OwningProcess $id -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -like '10.*' -and $_.State -ne 'Listen' } |
    ForEach-Object { $dir = if ($_.LocalPort -eq 5022) {'in '} else {'out'}; $k = "$dir $($_.RemoteAddress):$(if($dir -eq 'in '){'*'}else{$_.RemotePort}) $($_.State)"; if (-not $seen[$k]) { $seen[$k] = @{} }; $seen[$k][$_.LocalPort.ToString()+':'+$_.RemotePort] = 1 }
  Start-Sleep -Milliseconds 250 }
"distinct connections seen in ${Seconds}s:"; $seen.Keys | Sort-Object | ForEach-Object { "{0,-45} {1}" -f $_, $seen[$_].Count }

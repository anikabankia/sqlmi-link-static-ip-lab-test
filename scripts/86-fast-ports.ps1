param([string]$Targets, [string]$Ports)
# TCP connect tests in parallel, 4 s timeout. Targets: name=host;name=host   Ports: 1433;5022;11002
$jobs = foreach ($t in $Targets.Split(';')) { $n,$h = $t.Split('='); foreach ($p in $Ports.Split(';')) { $c = New-Object Net.Sockets.TcpClient; [pscustomobject]@{n=$n;h=$h;p=$p;c=$c;t=$c.ConnectAsync($h,[int]$p)} } }
Start-Sleep 4
foreach ($j in $jobs) { "{0,-22} {1,-60} {2,-6} open={3}" -f $j.n,$j.h,$j.p,($j.c.Connected); $j.c.Close() }

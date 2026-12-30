# HAProxy how-to for the MI link, tested as published (29 Dec 2026)

Source: https://github.com/colinweiner111/sqlmi-link-static-ip-lab, main branch, commit 898f7eb, unmodified (`upstream/`). Lab mode, `westus3`: two peered VNets, internal load balancer 10.0.1.10, two HAProxy VMs, SQL MI (GP, free offer, SQL Server 2025 format).

| Test | Direct route from SQL Server to the MI subnet | Link | SQL Server's outbound link connections |
|---|---|---|---|
| T1 as published | Open | HEALTHY in about 20 s | 10.0.4.13:11002 (the MI node), Established |
| T2 one NSG deny rule added | **Blocked** | **Failed** (LinkInitError) | New connections to 10.0.4.13:11002 unanswered (SynSent) |
| T3 rule removed, same link retried | Open | HEALTHY in about 30 s | First contact 10.0.1.10:5022, then 10.0.4.13:11002 |

**Conclusion:** the how-to works because its networks leave a direct route from SQL Server to the MI. First contact goes through the load balancer and proxy; the link's lasting connections go straight to the MI node.

## Differences from the published guide
- Deployed with `az deployment group create` using the same template and parameters as `deploy.ps1` (no PowerShell on this machine).
- The optional Linux test client was not deployed. `win-client` (SQL Server 2025, 10.1.1.10) was built separately; the template doesn't create it.
- The link was created with scripts and the ARM API, not the SSMS wizard.

## Notes
- `t0-invalid-setup-*` is a discarded run: my script hadn't created the SQL Server side.
- T2 shows 3 Established connections to the node. They are most likely left over from T1, since NSG rules don't cut existing connections. The link still failed.
- One run per test. Failover, and sending the MI's return connection through the proxy, were not tested.

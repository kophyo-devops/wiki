# Final project — Data center monitoring
[Learning index](../README.md)

Build a VM-first platform for Linux, network devices, HTTPS, application and database metrics; extend to Kubernetes only after base monitoring works. Document inventory, ownership, environment, target endpoint, auth, interval, dashboard, alert and runbook. For Cisco/Palo Alto/F5/storage/vCenter use supported vendor API or MIB with read-only account; validate firmware compatibility.

## Acceptance matrix
| Test | Expected result | Evidence |
|---|---|---|
| Native/Compose deployment | readiness, persistent data after restart | command output |
| Node exporter loss | up=0, firing then resolved | timestamps |
| HTTPS failure | probe_success=0 while exporter up | query |
| Application error | 5xx ratio increases | dashboard |
| DB outage in lab | database metric reflects failure | exporter output |
| Kubernetes discovery | new replica appears in targets | targets |
| HA replica loss | remaining replica collects, query continues | data gap measurement |
| Restore | configuration and historical data recover within agreed RTO/RPO | restore report |

## Handover
Record versions and checksums, inventory, topology, firewall matrix, credentials ownership (not values), retention and capacity measurements, backup schedule, restore results, escalation, dashboards and known limitations. Require change approval for production rollout. Test plan is not evidence of execution.

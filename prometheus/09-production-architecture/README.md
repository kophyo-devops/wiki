# Phase 09 — Production architecture

[Learning index](../README.md)

## HA and long-term storage
Two independent Prometheus replicas scrape identical targets; they do not replicate local TSDB. Place on separate failure domains with independent local disks. Set common cluster label and unique replica label. Send alerts to all Alertmanager peers directly; strip replica label from alerts for deduplication. Alertmanager peers gossip on TCP/UDP 9094. Thanos Query deduplicates with replica label; basic load balancing alone does not merge historical gaps.

```mermaid
flowchart LR
 A[Targets] --- P1[Prometheus A]
 A --- P2[Prometheus B]
 P1 --> S1[Sidecar A]
 P2 --> S2[Sidecar B]
 S1 --> O[Object storage]
 S2 --> O
 O --> SG[Store gateway]
 S1 --> Q[Thanos Query]
 S2 --> Q
 SG --> Q
 Q --- G[Grafana]
 P1 --> AM[Alertmanager peers]
 P2 --> AM
```

Thanos Sidecar uploads immutable TSDB blocks and exposes StoreAPI. For uploads set equal min/max block duration (typically 2h) per version documentation, and sufficient local retention for outages. Configure unique external labels, object storage IAM and encryption, Store Gateway, Compactor and Query. Use a single active compactor per applicable block stream unless supported partitioning is configured. Object storage is not a backup of recent WAL. Query/Grafana/Alertmanager also need redundancy for end-to-end HA. Mimir/VictoriaMetrics are alternative remote-write backends; validate tenant auth and dedup semantics.

## Sizing
100 targets × 1,000 series / 15s = 6,667 samples/s. At 2 bytes/sample × 30d ≈34.56 GB compressed samples per replica; 50% illustrative margin gives 51.84 GB, not final disk sizing. Measure WAL, indexes, cardinality, churn and compaction peak, leave free space, use local supported filesystem (avoid NFS for TSDB). Check retention flags/config against installed release. Scale vertically before sharding; sharding distributes targets while replication duplicates targets for availability.

## Federation and remote write
Federation scrapes selected aggregated metrics from /federate using honor_labels and match[]; does not copy all history. Remote write sends samples to configured backend with TLS/auth, queue tuning and backlog monitoring; interruptions longer than retained WAL can lose data. Companion ha-config.yml illustrates labels, alerts and remote write; merge selectively, replace endpoint and secret files before enabling.

## Security and change control
Use management VLAN, allowlist TCP scrape ports from approved monitoring IPs, SNMPv3 authPriv, TLS verification and private CA trust, non-root accounts, Grafana RBAC, VPN/SSO. Native web config supports TLS and bcrypt basic-auth (see web.yml.example); protect key and config files. Restrict admin/lifecycle API; use systemd reload. Avoid public exporters, especially blackbox and SNMP. Git review config with promtool; secrets via protected files or OpenBao integration with rotation.

## Backup, DR and monitoring
Back up configs, rules, Grafana DB and provisioning, Alertmanager config/state, certificates and consistent TSDB snapshots. Snapshot API requires explicit admin API enablement; limit to protected maintenance window. Validate restore on isolated VM with compatible version; verify query history, dashboards and notification routes. Set RPO/RTO with owner; object storage replication/versioning does not replace restore tests. Monitor prometheus_tsdb_head_series, rate(prometheus_tsdb_head_samples_appended_total[5m]), increase(prometheus_rule_evaluation_failures_total[5m]), prometheus_remote_storage_samples_pending, disk, scrape latency and notification failures. External heartbeat via existing monitoring platform detects total outage.

## Acceptance
Test replica failure, Alertmanager peer failure, object store outage, TLS expiry, remote write backlog and restore. Record measured recovery time and data gap. Do not claim HA until failure-domain and end-to-end tests pass. Initial design: 2 Prometheus VMs (4 vCPU/16 GiB each), 2 Alertmanager, 2 Grafana/Query if required, exporter pool and object store; size from measured workload.

References: https://prometheus.io/docs/prometheus/latest/storage/ · https://prometheus.io/docs/operating/security/ · https://thanos.io/tip/components/sidecar.md/

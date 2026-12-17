# Phase 05 — Grafana dashboards

[Learning index](../README.md)

## Installation
Native Ubuntu: follow https://grafana.com/docs/grafana/latest/setup-grafana/installation/debian/ for signed APT repository and install grafana. Verify systemctl status grafana-server, journalctl and port 3000. Alternatively use Phase 02 Compose. Change initial admin password, restrict anonymous access, use VPN/TLS and named accounts.

## Data source
Connections → Data sources → Prometheus. Native same VM http://127.0.0.1:9090; Compose http://prometheus:9090. Save & test. Companion datasource.yml is native provisioning example: install to /etc/grafana/provisioning/datasources and restart. For Compose mount it into /etc/grafana/provisioning/datasources and change URL. Avoid exposing Prometheus to browser directly.

## Build operations dashboard
| Panel | Query | Unit |
|---|---|---|
| Target health | up | Boolean |
| CPU | 100*(1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[$__rate_interval]))) | percent 0–100 |
| RAM | 100*(1-node_memory_MemAvailable_bytes/node_memory_MemTotal_bytes) | percent |
| Root usage | 100*(1-node_filesystem_avail_bytes{mountpoint="/"}/node_filesystem_size_bytes{mountpoint="/"}) | percent |
| Throughput | sum(rate(http_requests_total[$__rate_interval])) | req/s |
| TLS expiry | (probe_ssl_earliest_cert_expiry-time())/86400 | days |

Choose time series for trend, stat for health, bar gauge for capacity, table for inventory and state timeline for availability. Configure variable instance using label values of up with job=linux; query instance=~"$instance", enable multi-value and All. Set scrape interval in data source and use $__rate_interval for counters. No data should be visibly different from healthy zero.

Import community dashboard 1860 only after reviewing queries and exporter compatibility: https://grafana.com/grafana/dashboards/1860-node-exporter-full/. Export JSON and version control; provision immutable production dashboards from Git. Assign UID, folder, owner, review intervals and links to runbooks.

## Troubleshooting and acceptance
Data source error: test from Grafana runtime, not laptop; confirm DNS, TLS trust, credentials and timeout. Empty panel: run same query in Explore; check label values, time range, unit and rate window. Test dashboard on two servers and a failed target. Export JSON and restore into a test instance. Verify viewer cannot modify dashboard; editors have scoped access. Never publish sensitive labels to public dashboard.

Reference: https://grafana.com/docs/grafana/latest/datasources/prometheus/

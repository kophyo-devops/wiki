# Phase 03 — Infrastructure monitoring

[Learning index](../README.md)

## Node Exporter
On each Linux VM: sudo apt update && sudo apt install -y prometheus-node-exporter; sudo systemctl enable --now prometheus-node-exporter. Verify curl -fsS http://localhost:9100/metrics. Restrict 9100 to monitoring source IP via firewall; do not enable firewall blindly over SSH. On MON merge node job from scrape-jobs.yml under scrape_configs, validate and reload. Check up{job="linux"}.

CPU busy percentage: 100 * (1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m]))). Memory utilization: 100*(1-node_memory_MemAvailable_bytes/node_memory_MemTotal_bytes). Root filesystem pressure: 100*(1-node_filesystem_avail_bytes{mountpoint="/"}/node_filesystem_size_bytes{mountpoint="/"}). Network bits/s: rate(node_network_receive_bytes_total{device!="lo"}[5m])*8. Disk throughput: rate(node_disk_read_bytes_total[5m]). Load average is not CPU percent; normalize by core count if comparing different hosts. Check inode depletion separately.

## Blackbox
Install prometheus-blackbox-exporter on MON; locate config with systemctl cat prometheus-blackbox-exporter; use companion blackbox.yml after backup. Probe an authorized HTTPS URL: curl -G http://localhost:9115/probe --data-urlencode target=https://example.com --data-urlencode module=http_2xx. Inspect probe_success, probe_http_status_code, probe_duration_seconds, (probe_ssl_earliest_cert_expiry-time())/86400. DNS, TCP, ICMP and HTTP check different failure domains. ICMP requires appropriate capability; never broadly grant root. Limit exporter access because it can initiate outbound connections. Configure CA for private certificates.

## SNMP
Use official snmp_exporter pinned binary or package; generate snmp.yml with matching generator and vendor MIBs. Set auth profile network_v3 (authPriv; supported SHA/AES algorithms), read-only user and management ACL. Do not commit secrets. Test with snmpwalk from exporter host using protected credentials. Allow UDP 161 from exporter to device, TCP 9116 from Prometheus to exporter. Use if_mib module and inspect ifHCInOctets/ifHCOutOctets; rate(...[5m])*8 gives bit/s. Compare with ifHighSpeed*1000000 for utilization, checking nonzero speed. Filter administratively enabled critical interfaces before alarming. Vendor CPU/temp/storage metrics require MIB validation; do not assume every model exposes them.

## Troubleshooting
up=0: check DNS, route, TCP, firewall, TLS and endpoint timeout. probe_success=0 with up=1 means exporter scrape succeeded but service probe failed. SNMP timeout: check ACL, user/security level, engine/time synchronization, device load and module size. Track scrape_samples_post_metric_relabeling and duration to detect expensive collectors.

## Acceptance
Collect two VM targets, one HTTPS probe, one authorized SNMP device. Document baseline, failure and recovery. Record supported OIDs, scrape intervals and access policy.

References: https://github.com/prometheus/node_exporter · https://github.com/prometheus/blackbox_exporter · https://github.com/prometheus/snmp_exporter

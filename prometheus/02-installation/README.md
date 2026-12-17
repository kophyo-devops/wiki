# Phase 02 — Installation and configuration

[Learning index](../README.md)

## VM lab
Ubuntu 24.04 LTS amd64 reference; Ubuntu 26.04 may be used after package compatibility checks. Use isolated lab addresses: MON 192.0.2.10, APP 192.0.2.20, DB 192.0.2.30 (documentation addresses; replace with real lab IPs). MON 4 vCPU/8 GiB/60 GiB; APP and DB 2 vCPU/4 GiB each. Use NTP, DNS, SSH and firewall before deployment.

## Native binary
Choose supported release from https://prometheus.io/download/ and verify official SHA256 before extraction. Do not use an unpinned latest URL. Run on MON:
```bash
sudo apt update
sudo apt install -y curl wget ca-certificates tar
uname -m
read -rp 'Version (without v): ' V
cd /tmp
wget "https://github.com/prometheus/prometheus/releases/download/v${V}/prometheus-${V}.linux-amd64.tar.gz"
sha256sum "prometheus-${V}.linux-amd64.tar.gz"
# Compare with official checksum before continuing
tar xzf "prometheus-${V}.linux-amd64.tar.gz"
sudo useradd --system --no-create-home --shell /usr/sbin/nologin prometheus
sudo install -d /opt/prometheus /etc/prometheus/rules
sudo install -d -o prometheus -g prometheus /var/lib/prometheus
sudo cp -a "prometheus-${V}.linux-amd64" /opt/prometheus/
sudo ln -sfn "/opt/prometheus/prometheus-${V}.linux-amd64" /opt/prometheus/current
sudo install -m 0640 -o root -g prometheus prometheus.yml /etc/prometheus/prometheus.yml
sudo install -m 0644 prometheus.service /etc/systemd/system/prometheus.service
sudo -u prometheus /opt/prometheus/current/promtool check config /etc/prometheus/prometheus.yml
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus
curl -fsS http://127.0.0.1:9090/-/ready
```
Copy the companion files from this directory to /tmp before the install commands. For remote UI use SSH forwarding: ssh -L 9090:127.0.0.1:9090 user@MON_IP. Native binds loopback by default. For same host Grafana use localhost.

## Docker alternative
Install Docker per repository guide; choose verified image tags in .env (see compose.yaml). Run docker compose config, pull, up -d, ps, logs. Do not run native and Compose on the same port. Compose uses named volumes; do not run down -v unless intentionally destroying lab data. Grafana uses http://prometheus:9090. External exporters use actual reachable IPs; localhost inside container means that container.

## Upgrade / rollback
Back up config and consistent TSDB snapshot; read release notes and storage compatibility. Install new version alongside old, validate configuration with new promtool, switch symlink, restart, check readiness and targets. Rollback binary only if storage format is compatible; otherwise restore tested snapshot. Never delete WAL as first troubleshooting step.

## Diagnostics
systemctl status prometheus; journalctl -u prometheus -n 100; ss -lntp; df -h; curl /-/healthy and /-/ready. If permission denied check service user and parent paths. If bind fails check port conflict. If target fails inspect /targets and curl from same network namespace. Record versions, SHA256, service status and query up.

Reference: https://prometheus.io/docs/prometheus/latest/configuration/configuration/

# Phase 06 — Alerting and incident response

[Learning index](../README.md)

## Flow
Prometheus evaluates rules; alert becomes pending while expression is true, firing after for duration, resolved when false (subject to keep_firing_for if set). Alertmanager groups, deduplicates, routes, silences and inhibits notifications. Alertmanager does not evaluate PromQL.

## Installation and configuration
On native MON sudo apt install -y prometheus-alertmanager; systemctl cat prometheus-alertmanager to locate config and service user. Back up existing config. Install companion alertmanager.yml with real secret file and chat ID; validate with amtool check-config. Install alerts.yml under /etc/prometheus/rules. Add alerting.alertmanagers static target 127.0.0.1:9093 to prometheus.yml. Validate promtool check config and rules, reload Prometheus, restart or reload Alertmanager per service unit. Use email or Telegram receiver; keep tokens out of Git and restrict file permissions. For Compose use service DNS and mounted configs instead.

## Threshold design
Lab thresholds: scrape down 2m, CPU >90% 5m, root disk >85% 10m, TLS expiry <30d. Production page only for actionable impact, with owner and runbook. Use warning tickets for capacity trends; critical for service outage. Add absent() checks for disappeared expected targets and separate exporter failure vs probe failure. Inhibition requires matching labels and valid dependency relationships; never globally suppress independent outages.

## Incident runbook
Acknowledge alert; inspect target and dashboard; determine scope; check recent deployments; mitigate with approved rollback/failover; verify user-facing health; record timeline and incident owner; resolve and review. Silence only scoped maintenance with expiry. Test notification delivery independently with a heartbeat/dead-man receiver.

## Test
promtool test rules rules-test.yml (run from this folder); stop node exporter in lab; observe pending and firing; confirm Telegram or email delivery; restart exporter; verify resolved notification. Test a missing target, wrong TLS trust, and disabled notification receiver. Do not stop production service for practice. Store timestamps and evidence.

Reference: https://prometheus.io/docs/alerting/latest/configuration/ · https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/

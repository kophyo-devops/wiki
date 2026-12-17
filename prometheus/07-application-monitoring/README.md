# Phase 07 — Application monitoring

[Learning index](../README.md)

## Design
Instrument each replica directly, not a load-balanced URL. Use RED (rate/errors/duration) plus saturation and dependencies. Use stable route templates, status and method; avoid request IDs and user IDs. Protect /metrics via private listener or network ACL; exclude public access via reverse proxy.

## Express lab
Copy server.mjs into a new lab folder; npm init -y; npm install express prom-client; node server.mjs. Commit lockfile in your application repository. curl localhost:4000/api/users and /api/error (lab only), then /metrics. Add APP_IP:4000 to Prometheus job app. RPS sum(rate(http_requests_total[5m])); P95 histogram_quantile(0.95,sum by(le)(rate(http_request_duration_seconds_bucket[5m]))). Errors require 5xx numerator and total request denominator; see Phase 04. Observe event loop and RSS. Test under controlled load only.

## Next.js
Use Node runtime route handler exporting registry.metrics() with Content-Type registry.contentType and Cache-Control no-store. Keep registry on globalThis to avoid duplicate registration during development reload. Default process metrics do not instrument every route; wrap handlers or use OpenTelemetry. Multiple PM2 workers need per-worker metrics or appropriate aggregation. Do not scrape a load balancer that randomly selects workers.

## PostgreSQL
Create read-only monitoring role: CREATE ROLE prometheus WITH LOGIN CONNECTION LIMIT 5; GRANT pg_monitor TO prometheus; set password via psql backslash password command. Install supported postgres_exporter, configure DSN using protected secret file, sslmode=verify-full and matching CA/hostname. Add DB_IP:9187. Check pg_up, pg_stat_database_numbackends, rate(pg_stat_database_xact_commit[5m]), increase(pg_stat_database_deadlocks[5m]). Metric names vary by exporter version. On primary check pg_stat_replication state and pg_wal_lsn_diff(pg_current_wal_lsn(),replay_lsn). Alert on replication lag based on RPO, not arbitrary universal value. Verify query permissions and avoid expensive custom collectors.

## Redis
Deploy pinned redis_exporter with least-privilege ACL, password file and TLS trust; add APP_IP:9121. Monitor redis_up, redis_connected_clients, redis_memory_used_bytes, rate(redis_commands_processed_total[5m]), evictions and cache hit ratio. Check actual /metrics names. Avoid exposing Redis port to monitoring clients unnecessarily.

## Nginx / OpenResty
Enable stub_status on a loopback-only server at 127.0.0.1:8081/nginx_status, restrict access; nginx -t then reload. Run official nginx-prometheus-exporter with --nginx.scrape-uri=http://127.0.0.1:8081/nginx_status and firewall exporter port 9113. Monitor nginx_up, nginx_connections_active, rate(nginx_http_requests_total[5m]). Status code and upstream latency need application instrumentation, log exporter or custom OpenResty metrics.

## Business metrics and SLO
Counters for tickets_created_total, deliveries_completed_total; gauges for current backlog; histograms for resolution duration. Do not use metrics as exact billing ledger. Define availability SLI as successful eligible requests / eligible requests, agree SLO e.g. 99.9% over 30d; error budget 0.1%. Burn rate = observed error ratio / 0.001. Use multi-window burn-rate alerts after traffic and missing-data tests.

Acceptance: generate success and error traffic, validate counts and P95; simulate dependency failure in lab; verify user-impact alert and recovery. References: https://github.com/siimon/prom-client · https://github.com/prometheus-community/postgres_exporter · https://github.com/oliver006/redis_exporter · https://github.com/nginx/nginx-prometheus-exporter

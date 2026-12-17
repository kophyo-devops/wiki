# Phase 01 — Fundamentals

[Learning index](../README.md)

## Architecture and data model

Prometheus သည် pull-based metrics collector, local TSDB, PromQL engine နှင့် rule evaluator ဖြစ်သည်။ Exporter က system data ကို HTTP exposition format ပြောင်းပေးသည်။ Grafana က query လုပ်ပြီး Alertmanager က notification routing လုပ်သည်။

```mermaid
flowchart LR
 P[Prometheus] -->|HTTP scrape| E[Exporters]
 P -->|HTTP scrape| A[Application]
 P --> T[Local TSDB]
 G[Grafana] -->|PromQL| P
 P --> M[Alertmanager]
 M --> N[Operations team]
```

Metric name + complete label set = one time series. Sample = timestamp + value. Changing label values creates new series; avoid user IDs, email, raw URLs and request IDs. Use seconds, bytes and ratios as base units. A counter increases until reset; gauge rises or falls; classic histogram stores cumulative bucket counters, sum and count; summary calculates client-side quantiles which cannot be averaged across instances. Native histograms have a different representation; check client and server compatibility.

| Metric | Type | Example query |
|---|---|---|
| http_requests_total | Counter | rate(http_requests_total[5m]) |
| node_memory_MemAvailable_bytes | Gauge | node_memory_MemAvailable_bytes |
| http_request_duration_seconds | Histogram | histogram_quantile(0.95, sum by(le)(rate(http_request_duration_seconds_bucket[5m]))) |

Scrape interval is sampling frequency; evaluation interval is rule execution frequency; timeout must not exceed scrape interval. A failed scrape produces up=0, not a guarantee that a server is powered off. Missing series is not equivalent to zero. Pushgateway is for selected short-lived service-level batch jobs; it does not automatically expire metrics when the producer exits.

## Capacity exercise
100 targets × 1,000 series / 15 seconds ≈ 6,667 samples/s. Double the replicas and ingestion roughly doubles. Cardinality, churn and query complexity matter more than host count alone.

## Lab
After Phase 02, inspect /metrics and /targets. Compare up, scrape_duration_seconds, scrape_samples_scraped and prometheus_tsdb_head_series. Stop a lab exporter, observe failed scrape and restore. Explain why logs and traces are separate signals. Record screenshots and query output.

## Acceptance
- Explain pull vs push, counter resets, label cardinality and missing data.
- Identify the four classic metric types and choose the correct query.
- Explain RED, USE and golden signals: rate/errors/duration; utilization/saturation/errors; latency/traffic/errors/saturation.

References: https://prometheus.io/docs/introduction/overview/ · https://prometheus.io/docs/concepts/metric_types/

# Phase 04 — PromQL

[Learning index](../README.md)

## Query progression
Instant vector: up; range vector: up[5m]; scalar: 100. Selectors use =, !=, =~, !~. Regex is anchored. Use rate on counters before aggregation; use increase for estimated interval increase; gauges use avg_over_time, max_over_time, delta where appropriate. Rate handles counter resets; irate uses last two points and is generally unsuitable for sustained alerts.

| Goal | Query |
|---|---|
| Successful targets | sum by(job)(up) |
| Failed targets | count by(job)(up == 0) |
| Missing expected job | absent(up{job="linux"}) |
| RPS | sum(rate(http_requests_total[5m])) |
| CPU top 5 | topk(5,100*(1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m])))) |
| P95 classic histogram | histogram_quantile(0.95,sum by(le)(rate(http_request_duration_seconds_bucket[5m]))) |

## Error ratio and matching
Use 100 * (sum(rate(http_requests_total{status=~"5.."}[5m])) or vector(0)) / sum(rate(http_requests_total[5m])) for a single global service; denominator zero yields NaN. For per-service ratios preserve matching labels and zero-fill against denominator series, not a global vector. Gate alerts with minimum traffic. on(instance) chooses matching key; ignoring(label) removes a key; group_left permits many-to-one only if right-side keys are unique. Check count by(instance)(metric_info) before joining.

## Recording rules
See recording.yml. Install under /etc/prometheus/rules, check rules and config using promtool, reload. Names use level:metric:operations. Preserve relevant job/cluster labels. Check rule evaluation latency and failures.

## Advanced exercises
1. Compare rate(counter[5m]) with increase(counter[1h]) during restart.
2. Calculate per-instance RAM and filesystem usage, then topk.
3. Plot P50/P95/P99; explain bucket interpolation and why summary quantiles cannot be aggregated.
4. Compare offset 1d with current data; use subquery (sum(rate(http_requests_total[5m])))[1h:1m] for historical evaluation.
5. Inspect cardinality using /api/v1/status/tsdb. Remove unbounded labels at instrumentation source.
6. Demonstrate absent vs zero and a target removed from discovery.
7. Measure query cost before/after recording rule; do not blindly increase range or resolution.

Reference: https://prometheus.io/docs/prometheus/latest/querying/basics/ · https://prometheus.io/docs/prometheus/latest/querying/functions/

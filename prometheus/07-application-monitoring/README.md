# Phase 07 — Application Monitoring

[မာတိကာသို့](../README.md)

## 1. ဘာတွေ စောင့်ကြည့်ရမလဲ

CPU နဲ့ RAM ပုံမှန်ဖြစ်နေပေမယ့် API Error တက်နေတာ ဖြစ်နိုင်ပါတယ်။ Application ဘက်မှာ Request Rate၊ Error Rate၊ Duration (RED) နဲ့ Resource Saturation၊ Dependency Health တို့ကို တွဲကြည့်ရပါတယ်။

Replica တစ်ခုစီကို တိုက်ရိုက် Scrape လုပ်ပါ။ Load Balancer URL တစ်ခုတည်းကနေ Random Worker ကို Scrape လုပ်ရင် Counter တွေ မမှန်နိုင်ပါဘူး။ Route Template၊ Method နဲ့ Status ကို Label သုံးပြီး user_id၊ request_id နဲ့ raw URL မသုံးပါနဲ့။ /metrics ကို Public Access မဖွင့်ထားပါနဲ့။

## 2. Node.js Express

[server.mjs](./server.mjs) ကို Lab Folder အသစ်တစ်ခုထဲ ကူးပြီး အောက်ပါအတိုင်း Run ပါ။

```bash
npm init -y
npm install express prom-client
node server.mjs
```

```bash
curl http://localhost:4000/api/users
curl http://localhost:4000/api/error
curl http://localhost:4000/metrics
```

/api/error က Lab အတွက် တမင် 500 ပြန်ပေးထားတာပါ။ Production Application မှာ မထည့်ပါနဲ့။ Prometheus မှာ APP_IP:4000 ကို app Job အဖြစ် ထည့်ပါ။ Application Repository မှာ Lockfile သိမ်းထားပါ။

```promql
sum(rate(http_requests_total[5m]))
histogram_quantile(0.95,sum by(le)(rate(http_request_duration_seconds_bucket[5m])))
```

Error Rate ကို Phase 04 အတိုင်း တွက်ပါ။ Process RSS၊ Event Loop Lag နဲ့ Request Duration တို့ကို တွဲကြည့်ပါ။

## 3. Next.js

App Router မှာ Node Runtime သုံးတဲ့ Route Handler တစ်ခုကနေ registry.metrics() ပြန်ပေးနိုင်ပါတယ်။ Content-Type ကို registry.contentType၊ Cache-Control ကို no-store သတ်မှတ်ပါ။ Development Reload မှာ Registry ထပ်မဖန်တီးမိဖို့ globalThis သုံးနိုင်ပါတယ်။

Default Process Metrics ထုတ်ထားရုံနဲ့ API Route အားလုံးရဲ့ Request Count နဲ့ Latency မရပါဘူး။ Route Handler Instrumentation သို့မဟုတ် OpenTelemetry ထပ်ထည့်ရပါမယ်။ PM2 Cluster Mode ဆို Worker အလိုက် Metrics ရယူပုံကို သီးခြားစီစဉ်ပါ။

## 4. PostgreSQL

Exporter အတွက် Superuser မသုံးဘဲ Monitoring Account ဖန်တီးပါ။

```sql
CREATE ROLE prometheus WITH LOGIN CONNECTION LIMIT 5;
GRANT pg_monitor TO prometheus;
```

psql ထဲမှာ `\password prometheus` နဲ့ Password သတ်မှတ်ပါ။ postgres_exporter ကို Supported Version နဲ့ တင်ပြီး DSN ကို Protected Secret File ကနေ ပေးပါ။ sslmode=verify-full၊ မှန်ကန်တဲ့ Hostname နဲ့ CA Trust သုံးပါ။ DB_IP:9187 ကို Scrape Target ထည့်ပါ။

```promql
pg_up
pg_stat_database_numbackends
rate(pg_stat_database_xact_commit[5m])
increase(pg_stat_database_deadlocks[5m])
```

Exporter Version အလိုက် Metrics အမည် ကွာနိုင်လို့ /metrics မှာ အရင်ရှာကြည့်ပါ။ Primary မှာ Replication State နဲ့ WAL Lag ကို အောက်ပါ SQL နဲ့ စစ်နိုင်ပါတယ်။

```sql
SELECT application_name, state, sync_state,
       pg_wal_lsn_diff(pg_current_wal_lsn(), replay_lsn) AS lag_bytes
FROM pg_stat_replication;
```

Replication Lag Alert ကို ကိုယ့် RPO နဲ့ Workload အလိုက် သတ်မှတ်ပါ။ Custom Collector Query ကြောင့် Database ပေါ် Load မတက်ဖို့ စစ်ပါ။

## 5. Redis

redis_exporter ကို Version Pin လုပ်ပြီး Least-privilege ACL၊ Password File နဲ့ TLS Trust သုံးပါ။ APP_IP:9121 ကို Target ထည့်ပါ။ redis_up၊ redis_connected_clients၊ redis_memory_used_bytes၊ rate(redis_commands_processed_total[5m]) နဲ့ Eviction တွေကို ကြည့်ပါ။ Cache Hit Ratio တွက်ရာမှာ Hits နဲ့ Misses နှစ်ခုလုံး ပါရပါမယ်။ Redis Port ကို Monitoring အတွက် မလိုအပ်ဘဲ မဖွင့်ပါနဲ့။

## 6. Nginx / OpenResty

stub_status ကို Loopback မှာသာ ဖွင့်ပါ။

```nginx
server {
    listen 127.0.0.1:8081;
    location = /nginx_status {
        stub_status;
        allow 127.0.0.1;
        deny all;
        access_log off;
    }
}
```

```bash
sudo nginx -t
sudo systemctl reload nginx
curl http://127.0.0.1:8081/nginx_status
nginx-prometheus-exporter --nginx.scrape-uri=http://127.0.0.1:8081/nginx_status
```

Exporter တင်ပြီး TCP 9113 ကို Monitoring IP ကသာ ခေါ်နိုင်အောင် သတ်မှတ်ပါ။ nginx_up၊ nginx_connections_active၊ rate(nginx_http_requests_total[5m]) ကို စစ်ပါ။ HTTP Status Code နဲ့ Upstream Latency အတွက် stub_status တစ်ခုတည်း မလုံလောက်ပါဘူး။

## 7. Business Metrics နဲ့ SLO

Ticketing System ဆို tickets_created_total၊ tickets_open၊ ticket_resolution_duration_seconds စတဲ့ Metric တွေ ထည့်နိုင်ပါတယ်။ ဒါပေမယ့် Billing Record အတိအကျသိမ်းဖို့ Prometheus ကို မသုံးပါနဲ့။ Transactional Database ကိုပဲ Source of Truth ထားပါ။

Availability SLI ကို အောင်မြင်တဲ့ Eligible Request / Eligible Request စုစုပေါင်းနဲ့ တွက်ပါ။ SLO 99.9% ကို ရက် 30 အတွက် သတ်မှတ်ထားရင် Error Budget 0.1% ဖြစ်ပါတယ်။ Burn Rate က လက်ရှိ Error Ratio / 0.001 ဖြစ်ပါတယ်။ Alert မထုတ်ခင် Traffic နည်းချိန်နဲ့ Data ပျောက်ချိန်ကို စမ်းပါ။

ကိုးကားရန်: https://github.com/siimon/prom-client · https://github.com/prometheus-community/postgres_exporter · https://github.com/oliver006/redis_exporter · https://github.com/nginx/nginx-prometheus-exporter

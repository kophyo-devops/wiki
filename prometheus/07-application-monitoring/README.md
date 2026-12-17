# Phase 07 — Application Monitoring

[မာတိကာသို့](../README.md)

<img src="../assets/application-flow.svg" alt="application flow" width="960" />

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

## 8. Next.js မှာ Metrics Route ထည့်နည်း

Next.js App Router ရှိပြီးသား Project မှာ npm install prom-client လုပ်ပါ။ [nextjs/metrics.ts](./nextjs/metrics.ts) ကို src/lib/metrics.ts၊ [nextjs/route.ts](./nextjs/route.ts) ကို src/app/api/metrics/route.ts အဖြစ် ကူးပါ။ Project မှာ @/ Alias မရှိရင် Import Path ပြောင်းပါ။ npm run dev နဲ့ Run ပြီး စစ်ပါ။
```bash
curl -fsS http://localhost:3000/api/metrics | head -n 20
```

Default Runtime Metrics အပြင် Request Counter/Histogram ပါထည့်ချင်ရင် Express Example ထဲက Metric Definition ကို သင့် Route Handler Wrapper ထဲ ပြန်သုံးပါ။ PM2 Cluster Worker များတဲ့အခါ Load Balancer တစ်ခုတည်းမှ မယူဘဲ Per-worker Collection သို့မဟုတ် Aggregation သီးခြားပြင်ပါ။

## 9. PostgreSQL Exporter ကို တကယ်ချိတ်ခြင်း

Ubuntu DB VM မှာ Package ရှိမရှိ စစ်ပြီး တင်ပါ။
```bash
apt-cache policy prometheus-postgres-exporter
sudo apt install -y prometheus-postgres-exporter
systemctl cat prometheus-postgres-exporter
sudo systemctl edit prometheus-postgres-exporter
```

Override မှာ EnvironmentFile ကို ထည့်ပါ။
```ini
[Service]
EnvironmentFile=/etc/prometheus/postgres-exporter.env
```

Protected File ကို sudoedit နဲ့ ဖန်တီးပြီး အောက်ပါအတိုင်း ထည့်ပါ။ Password ထဲက URI Reserved Characters တွေကို Percent-encode လုပ်ပါ။ CA Path နဲ့ Hostname ကို Certificate နဲ့ ကိုက်ညီအောင် ပြောင်းပါ။
```dotenv
DATA_SOURCE_NAME=postgresql://prometheus:REPLACE_PASSWORD@db.lab.example:5432/postgres?sslmode=verify-full&sslrootcert=/etc/ssl/certs/lab-ca.crt
```

Root-only 0600 သတ်မှတ်ပြီး systemd Restart လုပ်ပါ။ Database pg_hba.conf မှာ Monitoring Connection ကိုသာ ခွင့်ပြုပါ။ TLS မတင်ရသေးရင် Lab-only Local Connection ကို သီးခြား စီမံပါ။
```bash
sudo chmod 600 /etc/prometheus/postgres-exporter.env
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus-postgres-exporter
sudo systemctl restart prometheus-postgres-exporter
curl -fsS http://127.0.0.1:9187/metrics | grep '^pg_up'
```

pg_up=1 မှ Database Connection အောင်မြင်တာပါ။ Prometheus up=1 တစ်ခုတည်းနဲ့ မလုံလောက်ပါဘူး။

## 10. Redis နဲ့ Nginx Exporter တင်ခြင်း

Redis Exporter အတွက် Version ရွေး၊ Official linux-amd64 Archive Download/Checksum စစ်ပြီး Extract လုပ်ပါ။ Password File ကို Protected Path မှာ သိမ်းပါ။ Binary ကို Service Account နဲ့ Run ပါ။ Nginx Exporter အတွက်လည်း အလားတူလုပ်ပါ။ Lab မှာ foreground နဲ့ အရင်စမ်းနိုင်ပါတယ်။
```bash
./redis_exporter --redis.addr=redis://127.0.0.1:6379 --web.listen-address=0.0.0.0:9121
./nginx-prometheus-exporter --nginx.scrape-uri=http://127.0.0.1:8081/nginx_status
```

ပထမ Command က Auth မပါတဲ့ isolated lab Redis အတွက်သာ ဖြစ်ပါတယ်။ Auth/TLS ရှိရင် Exporter Version ရဲ့ --help နဲ့ Flag စစ်ပြီး ACL Username၊ Password File၊ TLS CA သတ်မှတ်ပါ။ Redis Exporter အတွက် Protected REDIS_PASSWORD_FILE ကို Version က ပံ့ပိုးကြောင်း စစ်ပါ။ Production မှာ Password မပါတဲ့ Redis မသုံးပါနဲ့။ TCP 9121/9113 ကို MON IP ကသာ ခေါ်နိုင်အောင် ကန့်သတ်ပါ။

[application-scrape.yml](./application-scrape.yml) ကို Prometheus scrape_configs နဲ့ ပေါင်းပါ။ တကယ်တင်ထားတဲ့ Exporter Job တွေကိုသာ Enable လုပ်ပါ။

## 11. Request နဲ့ Error တမင်ဖန်တီးပြီး စစ်ခြင်း

```bash
for i in $(seq 1 30); do curl -s http://localhost:4000/api/users >/dev/null; sleep 1; done
for i in $(seq 1 5); do curl -s http://localhost:4000/api/error >/dev/null; sleep 1; done
```

Scrape Interval အနည်းဆုံး နှစ်ကြိမ်ကျော်မှ rate() Query ကို ကြည့်ပါ။ Request Count၊ 5xx Rate နဲ့ P95 ကို Dashboard မှာ နှိုင်းပါ။ Production URL မှာ Error Traffic တမင် မဖန်တီးပါနဲ့။

ကိုးကားရန်: https://github.com/siimon/prom-client · https://github.com/prometheus-community/postgres_exporter · https://github.com/oliver006/redis_exporter · https://github.com/nginx/nginx-prometheus-exporter


# Phase 05 — Grafana Dashboard

[မာတိကာသို့](../README.md)

## 1. Installation

Ubuntu မှာ [Official APT Installation Guide](https://grafana.com/docs/grafana/latest/setup-grafana/installation/debian/) အတိုင်း Signed Repository ထည့်ပြီး grafana Package Install လုပ်ပါ။ Phase 02 က Compose သုံးထားရင် ထပ်တင်ဖို့ မလိုပါဘူး။

```bash
sudo systemctl enable --now grafana-server
sudo systemctl status grafana-server
sudo journalctl -u grafana-server -n 50
sudo ss -lntp | grep 3000
```

ပထမဆုံး Login ဝင်တဲ့အခါ Admin Password ပြောင်းပါ။ Anonymous Access မလိုရင် ပိတ်ထားပြီး VPN၊ TLS နဲ့ သီးခြား User Account တွေ သုံးပါ။

## 2. Data Source ချိတ်ခြင်း

Grafana မှာ Connections → Data sources → Prometheus ကို ရွေးပါ။

| တင်ထားတဲ့ပုံစံ | URL |
| --- | --- |
| Native၊ VM တစ်လုံးတည်း | http://127.0.0.1:9090 |
| Docker Compose | http://prometheus:9090 |

Save & test နှိပ်ပါ။ File နဲ့ Provision လုပ်ချင်ရင် [datasource.yml](./datasource.yml) ကို /etc/grafana/provisioning/datasources မှာ ထည့်ပြီး Grafana Restart လုပ်ပါ။ Compose မှာ URL ပြောင်းပြီး File Mount လုပ်ရပါမယ်။

## 3. Dashboard တည်ဆောက်ခြင်း

| Panel | Query | Unit |
| --- | --- | --- |
| Target Health | up | Boolean |
| CPU | 100*(1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[$__rate_interval]))) | percent 0–100 |
| RAM | 100*(1-node_memory_MemAvailable_bytes/node_memory_MemTotal_bytes) | percent |
| Root Disk | 100*(1-node_filesystem_avail_bytes{mountpoint="/"}/node_filesystem_size_bytes{mountpoint="/"}) | percent |
| Request Rate | sum(rate(http_requests_total[$__rate_interval])) | req/s |
| TLS Expiry | (probe_ssl_earliest_cert_expiry-time())/86400 | days |

အချိန်နဲ့အမျှ ပြောင်းလဲမှုကို Time Series၊ တန်ဖိုးတစ်ခုကို Stat၊ Server အလိုက် Disk Usage ကို Bar Gauge၊ Up/Down History ကို State Timeline နဲ့ ပြလို့ကောင်းပါတယ်။ Data မရှိတာနဲ့ Healthy Zero ကို ခွဲပြပါ။

## 4. Variable သုံးခြင်း

Server တစ်လုံးစီ Dashboard ဆောက်မယ့်အစား instance ဆိုတဲ့ Query Variable တစ်ခုလုပ်ပါ။ up Metric ထဲက instance Label ကို ရွေးပြီး job=linux Filter ထည့်ပါ။ Multi-value နဲ့ All ကို လိုအပ်ရင် Enable လုပ်ပါ။

```promql
100*(1-avg by(instance)(
  rate(node_cpu_seconds_total{mode="idle",instance=~"$instance"}[$__rate_interval])
))
```

Data Source မှာ Scrape Interval မှန်မှန် သတ်မှတ်ထားရင် $__rate_interval က Counter Query အတွက် သင့်တော်တဲ့ Range ကို ရွေးပေးနိုင်ပါတယ်။

## 5. Community Dashboard နဲ့ Provisioning

Node Exporter Full Dashboard ID 1860 ကို [ဒီနေရာ](https://grafana.com/grafana/dashboards/1860-node-exporter-full/) ကနေ Import လုပ်နိုင်ပါတယ်။ ကိုယ်သုံးနေတဲ့ Exporter Version နဲ့ Query ကိုက်ညီမှု အရင်ကြည့်ပါ။ ပြင်ဆင်ပြီးတဲ့ Dashboard ကို JSON Export လုပ်၊ Git မှာ သိမ်းထားပါ။ Production မှာ Dashboard UID၊ Folder၊ Owner နဲ့ Runbook Link သတ်မှတ်ထားပါ။

## 6. ပြဿနာစစ်ဆေးခြင်း

Data Source ချိတ်မရရင် Laptop ကနေမဟုတ်ဘဲ Grafana Run နေတဲ့နေရာကနေ Prometheus ကို ခေါ်စမ်းပါ။ DNS၊ TLS၊ Authentication နဲ့ Timeout စစ်ပါ။ Panel မှာ Data မပြရင် Explore ထဲမှာ Query တူတူ Run ပြီး Label၊ Time Range၊ Unit နဲ့ Rate Window ကြည့်ပါ။

Server နှစ်လုံးနဲ့ Dashboard စမ်းပြီး Target တစ်လုံး Down ဖြစ်တဲ့အခါ ဘယ်လိုပြမလဲ ကြည့်ပါ။ JSON Export ပြန် Import လုပ်ကြည့်ပြီး Viewer Account က Dashboard ပြင်လို့မရကြောင်း စစ်ပါ။

ကိုးကားရန်: https://grafana.com/docs/grafana/latest/datasources/prometheus/

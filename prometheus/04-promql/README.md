# Phase 04 — PromQL ရေးသားနည်း

[မာတိကာသို့](../README.md)

## 1. Query အခြေခံ

up က Instant Vector ဖြစ်ပြီး အချိန်တစ်ခုမှာ ရှိတဲ့ Value တွေကို ပြပါတယ်။ up[5m] က Range Vector ဖြစ်လို့ ငါးမိနစ်အတွင်း Sample တွေကို ရွေးပေးပါတယ်။ 100 က Scalar ပါ။

Label Filter ရေးရာမှာ =၊ !=၊ =~၊ !~ ကို သုံးနိုင်ပါတယ်။ Regex က အစအဆုံး Match ဖြစ်ရပါတယ်။

```promql
up{job="linux"}
up{job!="prometheus"}
http_requests_total{status=~"5.."}
```

## 2. Counter နဲ့ Gauge

Counter အတွက် rate() က တစ်စက္ကန့် တိုးနှုန်း၊ increase() က သတ်မှတ်ထားတဲ့ အချိန်အတွင်း တိုးလာတဲ့ ပမာဏကို ခန့်မှန်းပေးပါတယ်။ Counter Reset ကိုလည်း ထည့်တွက်ပါတယ်။ irate() က နောက်ဆုံး Sample နှစ်ခုကိုသာ သုံးလို့ ရုတ်တရက် ပြောင်းလဲမှုကြည့်ရာမှာ ကောင်းပေမယ့် Alert အတွက် rate() ကို ပိုသုံးလေ့ရှိပါတယ်။

Gauge ကို ပျမ်းမျှယူချင်ရင် avg_over_time()၊ အမြင့်ဆုံးကို max_over_time()၊ ပြောင်းလဲမှုကို delta() သုံးနိုင်ပါတယ်။

## 3. အသုံးများတဲ့ Query များ

| ကြည့်ချင်တဲ့အရာ | Query |
| --- | --- |
| Scrape အောင်မြင်သော Target | sum by(job)(up) |
| Scrape မအောင်မြင်သော Target | count by(job)(up == 0) |
| သတ်မှတ်ထားတဲ့ Job ပျောက်နေခြင်း | absent(up{job="linux"}) |
| Request Per Second | sum(rate(http_requests_total[5m])) |
| CPU အများဆုံး Server ငါးလုံး | topk(5,100*(1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m])))) |
| P95 Latency | histogram_quantile(0.95,sum by(le)(rate(http_request_duration_seconds_bucket[5m]))) |

Counter တွေကို အရင် rate() လုပ်ပြီးမှ sum() လုပ်ပါ။ အဲဒီလိုမှ Instance တစ်ခု Restart ဖြစ်တာကို မှန်ကန်စွာ ထည့်တွက်နိုင်ပါမယ်။

## 4. Error Rate

Service တစ်ခုလုံးရဲ့ HTTP 5xx Percentage ကို အောက်ပါအတိုင်း တွက်နိုင်ပါတယ်။

```promql
100 * (
  sum(rate(http_requests_total{status=~"5.."}[5m])) or vector(0)
) / sum(rate(http_requests_total[5m]))
```

Request မရှိတဲ့အချိန် Denominator သုညဖြစ်လို့ NaN ရနိုင်ပါတယ်။ Alert ရေးတဲ့အခါ အနည်းဆုံး Traffic Condition ထည့်ပါ။ Service တစ်ခုစီအလိုက် တွက်ရင် Label တူညီမှုကို စစ်ပြီး Numerator မရှိတဲ့အခါ Denominator Series နဲ့ ကိုက်ညီစွာ Zero ဖြည့်ပါ။ Global vector(0) ကို တန်းမသုံးပါနဲ့။

## 5. Vector Matching နဲ့ Histogram

on(instance) က instance Label ကို အခြေခံပြီး Metric နှစ်ခုကို တွဲပေးပါတယ်။ ignoring(label) က သတ်မှတ်တဲ့ Label ကို Matching မှာ မထည့်တော့ပါဘူး။ group_left သုံးမယ်ဆို Right-hand Series က Matching Key တစ်ခုစီအတွက် တစ်ခုတည်းရှိဖို့ လိုပါတယ်။

Histogram က Bucket တွေကို အခြေခံပြီး Quantile ခန့်မှန်းတာပါ။ P95 0.5 seconds ဆို Request 95% ခန့် 0.5 seconds အတွင်း ပြီးတယ်လို့ နားလည်နိုင်ပါတယ်။ Bucket Design မကောင်းရင် ခန့်မှန်းမှုကလည်း ကွာနိုင်ပါတယ်။

## 6. Recording Rule

[recording.yml](./recording.yml) ကို /etc/prometheus/rules ထဲ ထည့်ပြီး promtool check rules၊ promtool check config နဲ့ စစ်ပါ။ Reload ပြီး instance:node_cpu_usage:ratio5m ကို Query လုပ်ပါ။ Dashboard အများကြီးက Query အရှည်ကို ထပ်ခါထပ်ခါ မတွက်ရတော့ပါဘူး။

## 7. လက်တွေ့လေ့ကျင့်ရန်

- Counter Restart ဖြစ်ချိန် rate() နဲ့ increase() ကို နှိုင်းကြည့်ပါ။
- Server အလိုက် RAM၊ Disk တွက်ပြီး topk() နဲ့ စီကြည့်ပါ။
- P50၊ P95၊ P99 ကို Graph တစ်ခုထဲ ပြပါ။
- offset 1d နဲ့ မနေ့က Data ကို နှိုင်းပါ။
- (sum(rate(http_requests_total[5m])))[1h:1m] လို့ Subquery စမ်းပါ။
- /api/v1/status/tsdb မှာ Cardinality ကြည့်ပါ။
- Target ကို Discovery ကနေ ဖယ်လိုက်တဲ့အခါ absent() နဲ့ up==0 ကွာခြားပုံ စမ်းပါ။

ကိုးကားရန်: https://prometheus.io/docs/prometheus/latest/querying/basics/ · https://prometheus.io/docs/prometheus/latest/querying/functions/

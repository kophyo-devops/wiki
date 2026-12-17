# Phase 01 — Prometheus အခြေခံ

[မာတိကာသို့](../README.md)

## 1. Prometheus ဘာလုပ်ပေးသလဲ

Server တစ်လုံး CPU တက်နေတာ၊ API Response Time ကြာနေတာ၊ Database Connection များနေတာကို အချိန်နဲ့အမျှ စောင့်ကြည့်နိုင်ဖို့ Prometheus ကို သုံးပါတယ်။ Target တွေဆီက Metrics ကို HTTP နဲ့ သွားယူပြီး TSDB ထဲမှာ သိမ်းထားပါတယ်။ ဒီအချက်အလက်တွေကို PromQL နဲ့ ပြန်ရှာနိုင်သလို Alert Rule သတ်မှတ်ပြီး Notification ပို့လို့လည်း ရပါတယ်။

```mermaid
flowchart LR
 P[Prometheus] -->|HTTP scrape| E[Exporters]
 P -->|HTTP scrape| A[Application]
 P --> T[Local TSDB]
 G[Grafana] -->|PromQL| P
 P --> M[Alertmanager]
 M --> N[Operations team]
```

Exporter က OS၊ Database သို့မဟုတ် Network Device က အချက်အလက်တွေကို Prometheus ဖတ်နိုင်တဲ့ Metrics Format အဖြစ် ပြောင်းပေးတာပါ။ Grafana က သိမ်းထားတဲ့ Metrics တွေကို Dashboard မှာ ပြပေးပြီး Alertmanager က Alert တွေကို သက်ဆိုင်ရာ Team ဆီ ပို့ပေးပါတယ်။

## 2. Metrics နဲ့ Time Series

```text
http_requests_total{method="GET",status="200"} 15000
```

ဒီဥပမာမှာ http_requests_total က Metric Name၊ method နဲ့ status က Labels၊ 15000 က Value ပါ။ Metric Name နဲ့ Label အစုတစ်ခုဟာ Time Series တစ်ခု ဖြစ်ပါတယ်။ Timestamp နဲ့ Value တစ်တွဲကို Sample လို့ခေါ်ပါတယ်။

Label တစ်ခုရဲ့ Value ပြောင်းသွားရင် Time Series အသစ် ဖြစ်လာပါတယ်။ user_id၊ email၊ request_id၊ raw URL တို့ကို Label အနေနဲ့ မသုံးသင့်ပါဘူး။ Series အရေအတွက် အဆမတန်များလာပြီး RAM နဲ့ Disk ပိုသုံးလာနိုင်ပါတယ်။ Unit တွေကို seconds၊ bytes၊ ratio စတဲ့ အခြေခံ Unit နဲ့ ထားပါ။

## 3. Metric Types

| အမျိုးအစား | အလုပ်လုပ်ပုံ | ဥပမာ |
| --- | --- | --- |
| Counter | တိုးသွားပြီး Process Restart မှာ Reset ဖြစ်နိုင်သည် | http_requests_total |
| Gauge | တိုးနိုင်သလို လျော့လည်းနိုင်သည် | node_memory_MemAvailable_bytes |
| Histogram | တိုင်းတာချက်တွေကို Bucket အလိုက် စုထားသည် | http_request_duration_seconds |
| Summary | Client ဘက်မှာ Quantile တွက်ထားသည် | Request Duration |

Counter ကို rate() နဲ့ တစ်စက္ကန့်အတွင်း တိုးနှုန်းတွက်နိုင်ပါတယ်။ Classic Histogram မှာ cumulative bucket၊ sum၊ count ပါပြီး Instance အများအပြားကို စုပြီး P95 တွက်လို့ရပါတယ်။ Summary မှာ တွက်ထားတဲ့ Quantile တွေကို အဲဒီလို ပျမ်းမျှယူလို့ မရပါဘူး။ Native Histogram အသုံးပြုရင် Client Library နဲ့ Prometheus Version ကိုက်ညီမှုကို စစ်ပါ။

## 4. Scrape Interval

Scrape Interval က Metrics ဘယ်နှစက္ကန့်တစ်ကြိမ် ယူမလဲဆိုတာပါ။ Evaluation Interval က Rule ဘယ်နှစက္ကန့်တစ်ကြိမ် စစ်မလဲဆိုတာ ဖြစ်ပါတယ်။ Scrape Timeout ဟာ Scrape Interval ထက် မကျော်ရပါဘူး။

up=0 ဆိုတာ Scrape မအောင်မြင်တာပါ။ Server မီးပိတ်သွားပြီလို့ တန်းမဆုံးဖြတ်သင့်ပါဘူး။ Firewall၊ TLS၊ DNS သို့မဟုတ် Exporter ပြဿနာလည်း ဖြစ်နိုင်ပါတယ်။ Metric မရှိတော့တာနဲ့ Value သုညဖြစ်တာလည်း မတူပါဘူး။

Pushgateway ကို အချိန်တိုအတွင်း ပြီးဆုံးသွားတဲ့ Batch Job အချို့အတွက် သုံးနိုင်ပါတယ်။ Job ပြီးတာနဲ့ Metrics အလိုအလျောက် ပျောက်သွားတာ မဟုတ်လို့ Lifecycle ကို ကိုယ်တိုင်စီမံရပါတယ်။

## 5. ပမာဏခန့်မှန်းခြင်း

Target 100၊ Target တစ်ခုမှာ Series 1,000 ရှိပြီး 15 seconds တစ်ကြိမ် Scrape လုပ်ရင် 100 × 1,000 ÷ 15 = တစ်စက္ကန့်လျှင် Sample 6,667 ခန့် ရပါမယ်။ HA Replica နှစ်လုံးဆို စုစုပေါင်း Ingestion နှစ်ဆနီးပါး ဖြစ်ပါတယ်။

## 6. လက်တွေ့စမ်းရန်

Phase 02 ပြီးတဲ့အခါ /metrics နဲ့ /targets ကို ကြည့်ပါ။ up၊ scrape_duration_seconds၊ scrape_samples_scraped၊ prometheus_tsdb_head_series တို့ကို Query လုပ်ပါ။ Lab Exporter ကို ခဏရပ်ပြီး Scrape မအောင်မြင်တာနဲ့ ပြန်တက်လာတာကို မှတ်ထားပါ။

RED (Rate, Errors, Duration) ကို Application မှာ၊ USE (Utilization, Saturation, Errors) ကို Infrastructure မှာ သုံးလေ့ရှိပါတယ်။ Metrics နဲ့ မသိနိုင်တဲ့ Error အသေးစိတ်ကို Logs၊ Service တစ်ခုကနေ တစ်ခုဆီ ကြာချိန်ကို Traces နဲ့ ဆက်စစ်နိုင်ပါတယ်။

ကိုးကားရန်: https://prometheus.io/docs/introduction/overview/ · https://prometheus.io/docs/concepts/metric_types/

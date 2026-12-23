[← Phase 10](../10-security/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 12](../12-cicd/README.md) →

# Phase 11 · Logging & Monitoring

Logs၊ PromQL နဲ့ Grafana ကို တွဲကြည့်ပြီး outage စစ်နိုင်မယ်။

## User က Ticket ထည့်လို့မရဘူးလို့ ပြောလာရင်

အရင်ဆုံး ဘယ်အချိန်က ဘယ် URL မှာ ဘယ် HTTP code ရလဲ မှတ်ပါ။ Log က request တစ်ခုချင်းရဲ့ သဲလွန်စ ပေးတယ်။ Metric က အဲဒီအချိန်မှာ request ဘယ်လောက် ထိခိုက်လဲ ပြတယ်။

```mermaid
flowchart LR
    A["API replicas"] -->|"stdout / stderr"| L["Docker local logs"]
    P["Prometheus"] -->|"GET /metrics"| A
    G["Grafana"] -->|"PromQL"| P
    P --> R["Alert rules"]
```

## Lab A · Monitoring ထည့်မယ်

```bash
cd "$LEARN/project"
dcmon() { docker compose -f compose.yaml -f monitoring.yaml "$@"; }
dcmon config --quiet
dcmon up -d --wait --wait-timeout 150
dcmon exec -T prometheus promtool check config /etc/prometheus/prometheus.yml
dcmon exec -T prometheus promtool check rules /etc/prometheus/rules.yml
dcmon logs --since 5m --timestamps --tail 20 web api
docker stats --no-stream
```

Terminal အသစ်ဖွင့်ရင် `dcmon` function ပြန်သတ်မှတ်ပါ။ [Overlay](../project/monitoring.yaml) က service နှစ်ခုထပ်တိုးတယ်။ ဒီ lab မှာ monitoring images က floating tag ဖြစ်လို့ release မှာ စမ်းထားတဲ့ version/digest အစားထိုးပါ။

- Prometheus မှာ `http://127.0.0.1:19090/targets` ကိုဖွင့်ပြီး `helpdesk` က UP ဖြစ်မဖြစ် စစ်ပါ။ Docker DNS ကနေ API address တွေကို ၁၀ စက္ကန့်ခြားရှာပြီး တစ်ခုချင်း scrape လုပ်တယ်။
- Grafana ကို `http://127.0.0.1:13000` မှာဖွင့်ပါ။ ပထမဆုံး login က `admin` နဲ့ ကိုယ့်စက်ထဲက `.local/grafana_password` ဖြစ်တယ်။ ဒီတန်ဖိုးကို log၊ chat နဲ့ screenshot မှာ မဖော်ပြပါနဲ့။ Grafana volume အရင်ကရှိရင် မူရင်း credential သုံးရနိုင်တယ်။
- Dashboards → New dashboard → Add visualization ကနေ `Helpdesk Prometheus` ရွေးပါ။ Query တစ်ခုစီကို panel တစ်ခုစီထည့်ပြီး Last 15 minutes၊ refresh 10s နဲ့ ကြည့်ပါ။ VM သုံးရင် SSH tunnel အတွက် `19090` နဲ့ `13000` ကိုပါ လွှဲပါ။

| Panel | PromQL | ဖတ်နည်း |
| --- | --- | --- |
| Reachable replicas | `sum(up{job="helpdesk"}) or vector(0)` | Scrape ရတဲ့ အရေအတွက် |
| Requests/sec | `sum(rate(helpdesk_requests_total[2m]))` | ၂ မိနစ်အတွင်း ပျမ်းမျှ GET/POST နှုန်း |
| Error count | `sum(increase(helpdesk_errors_total[2m]))` | Dependency error တိုးလာမှုကို အချိန်အကွာအဝေးအလိုက် ခန့်မှန်းထားတာ |
| Error % | `100 * sum(rate(helpdesk_errors_total[2m])) / sum(rate(helpdesk_requests_total[2m]))` | Request မရှိတဲ့အချိန် 0/0 ဖြစ်နိုင်တယ် |

Counter အတွက် sample နှစ်ခုအနည်းဆုံး လိုတယ်။ `up=1` ဆိုတာ metrics ဖတ်ရတာကိုသာ ပြတယ်။ `/ready` နဲ့ ပြင်ပက တကယ်သုံးနေတဲ့ endpoint ကိုလည်း စစ်ရမယ်။

## Lab B · Metrics ရသေးပေမယ့် API မသုံးနိုင်တဲ့အချိန်

Phase 08 ရဲ့ Lab ပေါ်မှာပဲ စမ်းပါ။ Monitoring တက်ပြီး ၃၀ စက္ကန့်လောက် ကြာမှ စပါ။

```bash
for i in {1..12}; do curl -sS -o /dev/null http://127.0.0.1:18080/api/tickets; sleep 1; done
dcmon stop cache
curl -i http://127.0.0.1:18080/ready
curl -i http://127.0.0.1:18080/api/tickets
dcmon logs --tail 15 api
curl -fsS 'http://127.0.0.1:19090/api/v1/query?query=up' | jq '.data.result'
dcmon start cache
dcmon up -d --wait --wait-timeout 120
bash smoke.sh
```

Redis မရချိန်မှာ API process ဆက်ရှိပြီး GET မှာ 503 ရမယ်။ Prometheus ရဲ့ Alerts စာမျက်နှာမှာ `HelpdeskAPIError` ကို စောင့်ကြည့်ပါ။ [rules.yml](../project/monitor/rules.yml) ထဲက `for` ကြာချိန် ပြည့်မှ Firing ဖြစ်တယ်။ ဒီ Lab မှာ Alertmanager receiver မချိတ်ထားလို့ ပြင်ပ notification မပို့ပါဘူး။

## လေ့ကျင့်ခန်း

`api` အကုန်ရပ်လိုက်ပြီး DNS discovery က target ဖြုတ်သွားရင် `up == 0` တစ်ခုတည်းနဲ့ ဖမ်းလို့ရမလား။

<details><summary>အဖြေကြည့်ရန်</summary>

Series ကိုယ်တိုင် ပျောက်သွားရင် zero ပြန်မလာနိုင်ဘူး။ `HelpdeskNoAPI` မှာ `absent(up{job="helpdesk"})` ကိုပါ ထည့်ထားတယ်။ Test အတွက် `dcmon stop api` လုပ်ပြီး တစ်မိနစ်ကျော် စောင့်ပါ။ `dcmon up -d --wait` နဲ့ ပြန်ဖွင့်ပြီး `bash smoke.sh` စစ်ပါ။

</details>

## နောက် Lab ဆီ မသွားခင်

```bash
dcmon stop grafana prometheus
dcmon rm -f grafana prometheus
docker compose ps
```

Monitor container တွေကိုသာ ဖယ်ပြီး data volume ထားတယ်။ Main stack ရဲ့ `local` logging driver မှာ file တစ်ခု 10 MB၊ အများဆုံး သုံးဖိုင် သတ်မှတ်ထားတယ်။ Production မှာ retention လိုအပ်ချက်အတိုင်း central log server ဆီ ပို့ပြီး token၊ cookie နဲ့ personal data ကို ဖယ်ထားပါ။

## ဆက်ဖတ်ရန်

[Local driver](https://docs.docker.com/engine/logging/drivers/local/) · [Prometheus](https://prometheus.io/docs/prometheus/latest/configuration/configuration/) · [Grafana](https://grafana.com/docs/grafana/latest/setup-grafana/configure-docker/)

---

[← Phase 10](../10-security/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 12](../12-cicd/README.md) →

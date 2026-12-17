# Phase 06 — Alerting နှင့် Incident Response

[မာတိကာသို့](../README.md)

## 1. Alert ဘယ်လိုအလုပ်လုပ်သလဲ

Prometheus က Alert Rule ကို စစ်ပါတယ်။ Condition ပြည့်လာရင် Pending ဖြစ်ပြီး for မှာ သတ်မှတ်ထားတဲ့ အချိန်အထိ ဆက်ပြည့်နေရင် Firing ဖြစ်ပါတယ်။ Condition ပြန်မပြည့်တော့ရင် Resolved Notification ပို့နိုင်ပါတယ်။ keep_firing_for သတ်မှတ်ထားရင် အဲဒီအချိန်ကိုလည်း ထည့်တွက်ရပါတယ်။

Alertmanager က PromQL မတွက်ပါဘူး။ ရောက်လာတဲ့ Alert တွေကို Grouping၊ Deduplication၊ Routing၊ Silence နဲ့ Inhibition လုပ်ပေးပါတယ်။

## 2. Alertmanager တင်ခြင်း

```bash
sudo apt install -y prometheus-alertmanager
systemctl cat prometheus-alertmanager
```

Service သုံးနေတဲ့ Config Path နဲ့ Account ကို စစ်ပါ။ မူရင်း Config ကို Backup ယူပြီး [alertmanager.yml](./alertmanager.yml) ထဲက Telegram Receiver ကို ကိုယ့် Bot Token File နဲ့ Chat ID အတိုင်း ပြင်ပါ။ Token ကို Git ထဲ မထည့်ပါနဲ့။ Service Account ကသာ ဖတ်နိုင်အောင် File Permission သတ်မှတ်ပါ။

[alerts.yml](./alerts.yml) ကို /etc/prometheus/rules ထဲ ထည့်ပါ။ prometheus.yml ရဲ့ အပေါ်ဆုံးအဆင့်မှာ အောက်ပါ Config ထည့်ပါ။

```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - "127.0.0.1:9093"
```

```bash
amtool check-config /path/to/alertmanager.yml
sudo /opt/prometheus/current/promtool check rules /etc/prometheus/rules/alerts.yml
sudo /opt/prometheus/current/promtool check config /etc/prometheus/prometheus.yml
sudo systemctl restart prometheus-alertmanager
sudo systemctl reload prometheus
```

Compose သုံးရင် localhost အစား Service DNS သုံးပြီး Config File တွေ Mount လုပ်ပါ။

## 3. Threshold သတ်မှတ်ခြင်း

| Alert | Lab Threshold |
| --- | --- |
| InstanceDown | Scrape မရတာ 2m |
| HighCPU | 90% ကျော်တာ 5m |
| RootDiskFull | 85% ကျော်တာ 10m |
| WebsiteDown | Probe မအောင်မြင်တာ 2m |
| TLSExpiring | Certificate 30d အောက် |

Production မှာ ဒီတန်ဖိုးတွေကို တန်းမသုံးပါနဲ့။ ပုံမှန် Workload၊ User Impact၊ SLA နဲ့ Team ရဲ့ တုံ့ပြန်နိုင်မှုကို အခြေခံပြီး သတ်မှတ်ပါ။ Capacity Warning ကို Ticket ဖွင့်ပေးနိုင်ပြီး Service Down ကိုတော့ ချက်ချင်း Notification ပို့နိုင်ပါတယ်။ Discovery ကနေ Target ပျောက်တာကို absent() နဲ့ ထပ်စစ်ဖို့ လိုနိုင်ပါတယ်။

Maintenance အတွက် Silence လုပ်ရင် သက်ဆိုင်တဲ့ Label နဲ့ အချိန်ကန့်သတ်ပါ။ Inhibition လုပ်ရာမှာ Dependency တကယ်ဆက်စပ်မှ သုံးပါ။ သီးခြားပြဿနာတွေကို မှားပြီး မဖိနှိပ်မိဖို့ လိုပါတယ်။

## 4. Alert စမ်းသပ်ခြင်း

ဒီ Folder ထဲမှာ အောက်ပါ Command Run ပါ။

```bash
promtool test rules rules-test.yml
```

Lab VM မှာ Node Exporter ကို ခဏရပ်ပြီး Pending၊ Firing၊ Notification ရောက်တဲ့အချိန်ကို မှတ်ပါ။ ပြန်ဖွင့်ပြီး Resolved Notification ရောက်မရောက် စစ်ပါ။ Production မှာ ဒီလိုစမ်းမယ်ဆို Change Approval ယူပါ။

## 5. Incident ဖြစ်လာတဲ့အခါ

Alert ရရင် အရင်ဆုံး Target၊ Dashboard နဲ့ ထိခိုက်နေတဲ့ Service အတိုင်းအတာကို စစ်ပါ။ မကြာသေးခင်က Deployment သို့မဟုတ် Configuration ပြောင်းထားတာ ရှိမရှိ ကြည့်ပါ။ လိုအပ်ရင် အတည်ပြုထားတဲ့ Rollback သို့မဟုတ် Failover လုပ်ပြီး User ဘက်က Service ပြန်ရမရ စမ်းပါ။ ဖြစ်စဉ်အချိန်၊ ဖြေရှင်းသူနဲ့ အကြောင်းရင်းကို မှတ်တမ်းထားပါ။

Monitoring System တစ်ခုလုံး Down ရင် Notification မရနိုင်တာကြောင့် သီးခြား Heartbeat Monitoring လည်း ထားသင့်ပါတယ်။

ကိုးကားရန်: https://prometheus.io/docs/alerting/latest/configuration/ · https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/

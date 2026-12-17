# Final Project — Data Center Monitoring

[မာတိကာသို့](../README.md)

အရင်ဆုံး Linux VM၊ Network Device၊ HTTPS Service၊ Application နဲ့ Database တို့ကို Monitor လုပ်နိုင်တဲ့ Platform တစ်ခု တည်ဆောက်ပါ။ အခြေခံအပိုင်း အလုပ်လုပ်ပြီးမှ Kubernetes နဲ့ HA ကို ဆက်ထည့်ပါ။

Target တစ်ခုစီအတွက် Hostname၊ IP၊ Owner၊ Environment၊ Endpoint၊ Authentication၊ Scrape Interval၊ Dashboard၊ Alert နဲ့ Runbook တို့ကို စာရင်းပြုစုပါ။ Cisco၊ Palo Alto၊ F5၊ Storage နဲ့ vCenter အတွက် Vendor က ပံ့ပိုးထားတဲ့ API သို့မဟုတ် MIB ကို Read-only Account နဲ့ သုံးပါ။ Firmware Version နဲ့ ကိုက်ညီမှု စစ်ပါ။

## Acceptance Test

| စမ်းသပ်မည့်အရာ | ရရှိရမည့်ရလဒ် | မှတ်တမ်း |
| --- | --- | --- |
| Native / Compose | Restart ပြီး Readiness နဲ့ Data ပြန်ရခြင်း | Command Output |
| Node Exporter ရပ်ခြင်း | up=0၊ Firing နဲ့ Resolved | Timestamp |
| HTTPS Failure | Exporter up ဖြစ်ပြီး probe_success=0 | Query |
| Application Error | 5xx Ratio တက်လာခြင်း | Dashboard |
| Lab DB Outage | Database Metric မှာ Failure ပြခြင်း | Exporter Output |
| Kubernetes Discovery | Replica အသစ် Targets မှာ ပေါ်ခြင်း | Targets |
| HA Replica Loss | ကျန် Replica က Scrape ဆက်လုပ်နိုင်ခြင်း | Data Gap |
| Restore | သတ်မှတ်ထားတဲ့ RTO/RPO အတွင်း Config နဲ့ History ပြန်ရခြင်း | Restore Report |

## Handover မှာ ပါရမည့်အရာ

Software Version နဲ့ Checksum၊ Inventory၊ Topology၊ Firewall Matrix၊ Credential Owner (Password မပါ)၊ Retention၊ Capacity Measurement၊ Backup Schedule၊ Restore Result၊ Escalation Contact၊ Dashboard နဲ့ သိရှိထားတဲ့ Limitation တွေကို မှတ်တမ်းထားပါ။ Production မှာ မတင်ခင် Change Approval ယူပါ။

ဒီ Test Plan က စမ်းသပ်ဖို့ သတ်မှတ်ထားတာပါ။ အမှန်တကယ် စမ်းပြီး အောင်မြင်ကြောင်း အထောက်အထား မဟုတ်သေးပါဘူး။

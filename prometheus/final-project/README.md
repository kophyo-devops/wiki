# Final Project — Data Center Monitoring

[မာတိကာသို့](../README.md)

<img src="../assets/ha-thanos.svg" alt="ha thanos" width="960" />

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

## လက်တွေ့တည်ဆောက်ရမည့် အစဉ်

1. Phase 02 အတိုင်း MON VM တင်ပြီး Self-scrape စစ်ပါ။
2. Phase 03 အတိုင်း Linux နှစ်လုံးနဲ့ HTTPS Probe ထည့်ပါ။
3. Phase 04/05 နဲ့ CPU၊ Memory၊ Disk၊ Availability Dashboard ဆောက်ပါ။
4. Phase 06 နဲ့ Notification ပို့ပြီး Lab Failure တစ်ခု စမ်းပါ။
5. Phase 07 Application/Database Metrics နဲ့ User Impact ကို တွဲစစ်ပါ။
6. Kubernetes ရှိရင် Phase 08 မှာ ServiceMonitor ထည့်ပါ။
7. Phase 09 နဲ့ HA၊ Backup၊ Restore ကို စမ်းပါ။

## Test Record နမူနာ

| Field | ဖြည့်ရမည့်အချက် |
| --- | --- |
| Test ID | MON-AT-001 |
| Environment | Lab / Staging / Production |
| Date | စမ်းသပ်ရက် |
| Precondition | Target up=1 |
| Action | Lab Exporter stop |
| Expected | Alert firing, receiver notified |
| Actual | လက်တွေ့ရလဒ် |
| Evidence | Screenshot / command output |
| Recovery | Exporter start, resolved |
| Result | PASS / FAIL / NOT RUN |

[acceptance-checklist.md](./acceptance-checklist.md) ကို Copy လုပ်ပြီး ကိုယ်တိုင် စမ်းသပ်ပြီးမှ အမှန်ခြစ်ပါ။


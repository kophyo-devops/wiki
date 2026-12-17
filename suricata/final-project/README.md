# Final Project — VM-based Network Security Monitoring

Client VM၊ Web Server VM၊ Suricata sensor VM နဲ့ SIEM VM သုံးပြီး passive IDS ကို အစအဆုံး တည်ဆောက်ပါ။ မူလ traffic လမ်းကြောင်းကို မပြောင်းဘဲ mirror ထားပါ။

<img src="../assets/architecture.svg" alt="Final project architecture" width="960" />

Acceptance test:

- [ ] Config test အောင်မြင်ပြီး service restart ပြီးလည်း အလုပ်လုပ်သည်။
- [ ] Client/server ပုံမှန် traffic အဆင်ပြေသည်။
- [ ] Local ICMP alert ကို sensor မှာ တွေ့သည်။
- [ ] Alert ကို SIEM ထိ ရောက်ကြောင်း စစ်နိုင်သည်။
- [ ] Peak load lab မှာ packet loss ကို မှတ်တမ်းတင်ထားသည်။
- [ ] Backup၊ rule update၊ restore နှင့် rollback စမ်းပြီးသည်။

IPS ကို ဒုတိယအဆင့် isolated lab မှာသာ စမ်းပြီး သီးသန့် acceptance report ထုတ်ပါ။

[မာတိကာ](../README.md)

# Final Project — VM-based Network Security Monitoring

← [Phase 08 — Production](../08-production/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc)

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Project Architecture](#architecture)
- [Acceptance Test](#acceptance-test)
- [Next Step](#next-step)

<a name="architecture"></a>

## Project Architecture

Client VM၊ Web Server VM၊ Suricata sensor VM နဲ့ SIEM VM သုံးပြီး passive IDS ကို အစအဆုံး တည်ဆောက်ပါ။ မူလ traffic လမ်းကြောင်းကို မပြောင်းဘဲ mirror ထားပါ။

<img src="../assets/architecture.svg" alt="Final project architecture" width="960" />

<a name="acceptance-test"></a>

## Acceptance Test

Acceptance test:

- [ ] Config test အောင်မြင်ပြီး service restart ပြီးလည်း အလုပ်လုပ်သည်။
- [ ] Client/server ပုံမှန် traffic အဆင်ပြေသည်။
- [ ] Local ICMP alert ကို sensor မှာ တွေ့သည်။
- [ ] Alert ကို SIEM ထိ ရောက်ကြောင်း စစ်နိုင်သည်။
- [ ] Peak load lab မှာ packet loss ကို မှတ်တမ်းတင်ထားသည်။
- [ ] Backup၊ rule update၊ restore နှင့် rollback စမ်းပြီးသည်။

<a name="next-step"></a>

## Next Step

IPS ကို ဒုတိယအဆင့် isolated lab မှာသာ စမ်းပြီး သီးသန့် acceptance report ထုတ်ပါ။

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 08 — Production](../08-production/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc)

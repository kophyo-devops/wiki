# Phase 08 — Production

← [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Final Project — Final Project](../final-project/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Network Placement](#network-placement)
- [Production Checklist](#checklist)
- [Monitoring Commands](#monitoring)
- [Production Validation](#validation)

<a name="network-placement"></a>

## Network Placement

Data center မှာ firewall အနောက်ဘက်၊ server VLAN အဝင်အထွက် သို့မဟုတ် core switch ရဲ့ SPAN/TAP မှာ passive IDS စတင်ထားနိုင်ပါတယ်။ North-south နဲ့ east-west visibility ကို သီးခြားတွက်ပါ။

<a name="checklist"></a>

## Production Checklist

- Throughput၊ packets per second၊ rule count၊ CPU၊ RAM နဲ့ disk writes ကို peak traffic မှာ တိုင်းပါ။
- EVE JSON stats မှ capture kernel drops ကို စစ်ပါ။ Counter delta နဲ့ packet loss ကို တိုင်းပြီး NIC/CPU capacity ကို ပြန်ညှိပါ။
- Rule update မတိုင်ခင် config backup၊ staging test၊ approval နဲ့ rollback ပြင်ပါ။
- IPS သုံးမယ်ဆိုရင် bypass/fail-open သို့မဟုတ် fail-closed policy၊ HA topology၊ maintenance window နဲ့ outage test သတ်မှတ်ပါ။
- Management access ကို သီးခြား VLAN၊ least privilege နဲ့ ထိန်းပါ။ Log payload မှာ sensitive data ပါနိုင်လို့ retention/access control ထည့်ပါ။

<a name="monitoring"></a>

## Monitoring Commands

```bash
sudo journalctl -u suricata --since today --no-pager
sudo tail -n 2000 /var/log/suricata/eve.json | jq 'select(.event_type=="stats") | .stats.capture'
df -h
```

<a name="validation"></a>

## Production Validation

Production တင်မယ့် config အပြည့်အစုံနဲ့ capacity ကို ကိုယ့် environment အတိုင်း validation လုပ်ပြီးမှ အသုံးပြုပါ။

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Final Project — Final Project](../final-project/README.md) →

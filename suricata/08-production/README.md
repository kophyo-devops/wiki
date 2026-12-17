# Phase 08 — Production

← [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Final Project — Final Project](../final-project/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Network Placement](#network-placement)
- [Production Checklist](#checklist)
- [Monitoring Commands](#monitoring)
- [Production Validation](#validation)
- [Lab, UAT & Production Gates](#environment-gates)
- [Operation Handover](#handover)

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


<a name="environment-gates"></a>

## Lab, UAT & Production Gates

Web Dashboard ပါဝင်သော NDR stack အတွက် [Clear NDR Community production runbook](../07-siem-integration/clear-ndr/production/README.md) ကို ကြည့်ပါ။ Community edition ကို commercial Enterprise support အစားထိုးလို့ မယူဆပါနှင့်။

Docker deployment အတွက် [Lab / UAT / Production Docker Compose runbook](../02-installation/docker/README.md) နှင့် [Production docker-compose.yml](../02-installation/docker/production/docker-compose.yml) ကို အသုံးပြုပါ။ Image digest promotion၊ ruleset validation၊ rollback နှင့် log retention အဆင့်တွေကို သီးသန့် ထည့်ထားပါတယ်။

| Environment | Goal | Exit criteria |
|---|---|---|
| Lab | Install၊ capture၊ alert၊ block စမ်းရန် | Config test၊ positive/negative test pass |
| UAT | Production-like topology နှင့် service regression | Approved test matrix၊ performance baseline၊ rollback pass |
| Production | Controlled rollout | Change approval၊ maintenance window၊ backup၊ support owner ready |

Production change မတိုင်မီ network path၊ VLAN၊ traffic volume၊ service owner၊ detection coverage၊ RTO၊ retention၊ fail-open/fail-closed design တို့ကို အတည်ပြုပါ။ Acceptable latency နှင့် packet-loss threshold ကို service owner နှင့် သတ်မှတ်ပါ။ IDS mode နဲ့ baseline စုဆောင်းပြီး false positives ကို သုံးသပ်ပါ။ IPS rollout မှာ approved rule group အနည်းငယ်ဖြင့် စတင်ပြီး regression test ပြန်လုပ်ပါ။

<a name="handover"></a>

## Operation Handover

Daily: Dashboard တွင် sensor health၊ last event timestamp၊ alert queue၊ packet drop counter၊ ingestion delay နဲ့ storage usage ကြည့်ပါ။ Analyst က alert တစ်ခုချင်းစီကို service context နဲ့ စစ်ပြီး case ID သတ်မှတ်ပါ။

Weekly: rule update မတိုင်မီ backup၊ staged config test၊ approved ruleset diff နှင့် rollback ပြင်ပါ။ Update ပြီးလျှင် known benign lab test event နှင့် dashboard ingestion ကို စစ်ပါ။

Monthly: retention policy၊ certificate expiration၊ account access၊ software security updates၊ restore test နဲ့ capacity trend ကို review လုပ်ပါ။

```bash
sudo systemctl is-active suricata
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo journalctl -u suricata --since '24 hours ago' -p warning
df -h /var/log/suricata
sudo tail -n 2000 /var/log/suricata/eve.json | jq -c 'select(.event_type=="stats") | .stats.capture'
```

Counter အကြွင်းမဲ့တန်ဖိုးထက် interval နှစ်ခုကြား delta ကို သုံးပါ။ Log rotation နှင့် stats interval အလိုက် output မရှိနိုင်လို့ dashboard time range နှင့် current log ကို စစ်ပါ။

Handover checklist:
- [ ] Architecture diagram၊ NIC/VLAN mapping၊ management URL၊ owner
- [ ] Package/image version၊ config/ruleset backup နှင့် restore procedure
- [ ] Dashboard accounts/roles (password မပါ)
- [ ] Lab/UAT acceptance evidence၊ known issues နှင့် change record
- [ ] Alert escalation matrix၊ support contact၊ maintenance schedule
- [ ] Production rollback/bypass test evidence၊ recovery procedure

ဒီ runbook က example ဖြစ်ပြီး organization-specific thresholds၊ approval authority နှင့် actual deployment evidence ဖြည့်ရန် လိုပါသေးတယ်။


---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Final Project — Final Project](../final-project/README.md) →

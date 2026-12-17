# Phase 06 — IPS Lab

← [Phase 05 — IDS Lab](../05-ids-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Prerequisites](#prerequisites)
- [Inline Configuration](#inline-configuration)
- [Drop Rule](#drop-rule)
- [Validation & Rollback](#validation)

<a name="prerequisites"></a>

## Prerequisites

IDS အောင်မြင်ပြီးမှ သီးခြား isolated lab မှာ inline IPS စမ်းပါ။ Linux NFQUEUE သို့မဟုတ် NIC နှစ်ခုဖြင့် <a name="inline-configuration"></a>

## Inline Configuration

AF_PACKET inline mode အသုံးပြုနိုင်ပါတယ်။ Management NIC ကို data path နဲ့ ခွဲထားပါ။ Console access နဲ့ rollback အစီအစဉ်ရှိမှ ပြောင်းပါ။

AF_PACKET inline အတွက် YAML ရဲ့ af-packet section နမူနာ (interface names ကို ပြောင်းရန်):

```yaml
af-packet:
  - interface: ens192
    cluster-id: 98
    cluster-type: cluster_flow
    copy-mode: ips
    copy-iface: ens224
    use-mmap: yes
  - interface: ens224
    cluster-id: 99
    cluster-type: cluster_flow
    copy-mode: ips
    copy-iface: ens192
    use-mmap: yes
```

NIC နှစ်ခု MTU တူရမယ်၊ data path ကို OS bridge နဲ့ ထပ်မချိတ်ပါနဲ့။ Capture runmode နဲ့ NIC offload settings ကို စစ်ပါ။

<a name="drop-rule"></a>

## Drop Rule

```text
drop icmp any any -> $HOME_NET any (msg:"LAB block ICMP"; itype:8; sid:1000002; rev:1;)
```

<a name="validation"></a>

## Validation & Rollback

Configuration test အောင်ပြီး inline lab မှာသာ rule activate လုပ်ပါ။ Ping ပိတ်သွားသော်လည်း သတ်မှတ်ထားတဲ့ TCP service ဆက်သုံးနိုင်ကြောင်း စစ်ပါ။ Failure ဖြစ်ရင် console ကနေ lab bypass path သို့ ပြန်ချိတ်ပြီး IDS config ပြန်တင်ပါ။ Live network တွင် draft ကို တိုက်ရိုက်မသုံးပါနှင့်။

[Official IPS guide](https://docs.suricata.io/en/latest/ips/setting-up-ipsinline-for-linux.html)

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 05 — IDS Lab](../05-ids-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) →

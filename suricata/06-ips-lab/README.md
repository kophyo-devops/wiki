# Phase 06 — IPS Lab

← [Phase 05 — IDS Lab](../05-ids-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Prerequisites](#prerequisites)
- [Inline Configuration](#inline-configuration)
- [Drop Rule](#drop-rule)
- [Validation & Rollback](#validation)
- [IDS to IPS Migration](#migration)
- [UAT Test Cases](#uat-tests)

<a name="prerequisites"></a>

## Prerequisites

IDS အောင်မြင်ပြီးမှ သီးခြား isolated lab မှာ inline IPS စမ်းပါ။ Linux NFQUEUE သို့မဟုတ် NIC နှစ်ခုဖြင့် AF_PACKET inline mode အသုံးပြုနိုင်ပါတယ်။ Management NIC ကို data path နဲ့ ခွဲထားပါ။ Console access နဲ့ rollback အစီအစဉ်ရှိမှ ပြောင်းပါ။

<a name="inline-configuration"></a>

## Inline Configuration

AF_PACKET inline အတွက် YAML ရဲ့ af-packet section နမူနာ (interface names ကို ပြောင်းရန်):

```yaml
stream:
  inline: auto

runmode: workers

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


<a name="migration"></a>

## IDS to IPS Migration — Step by Step


<img src="../../assets/guide-diagrams/suricata-inline.svg" alt="Suricata inline IPS — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://docs.suricata.io/en/latest/ips/setting-up-ipsinline-for-linux.html)

IDS မှာ mirror port တစ်ခုတည်းနဲ့ စစ်တာပါ။ IPS မှာ Client နှင့် Server ကြား Suricata ကို မဖြစ်မနေ ဖြတ်ရပါမယ်။ alert ကို drop ပြောင်းရုံနဲ့ IDS က IPS မဖြစ်ပါ။

```text
IDS: Client --- Switch --- Server
                  |
                mirror
                  |
              Suricata

IPS: Client --- Segment A --- Suricata --- Segment B --- Server
                               |    |
                            ens192 ens224
                               |
                          separate management NIC
```

Step 1: Lab network A/B ကို L2 အရ သီးခြားထားပါ။ Client 192.168.50.10/24၊ Server 192.168.50.20/24 ကို သတ်မှတ်ပြီး sensor data NIC နှစ်ခုကို network တစ်ခုစီ ချိတ်ပါ။ Management NIC သီးခြားထားပါ။ VM hypervisor မှာ forwarded MAC addresses ကို permit လုပ်ဖို့ လိုနိုင်ပါတယ်။ Dedicated lab port group မှာသာ လိုအပ်သလောက် security policy ပြောင်းပါ။

Step 2: Config နှင့် rules backup ယူပါ။

```bash
sudo tar -czf /root/suricata-pre-ips-$(date +%F-%H%M).tar.gz /etc/suricata /var/lib/suricata/rules
ip -br link
ip -br addr
sudo systemctl stop suricata
```

Step 3: Inline config အပေါ်က နမူနာအတိုင်းပြင်ပါ။ ပထမစမ်းသပ်မှုမှာ interface နှစ်ခုရဲ့ copy-mode ကို tap ထားပါ။ ဒီ AF_PACKET tap mode က inline topology အတွင်း forward လုပ်ပေမယ့် rule နဲ့ block မလုပ်ပါ။ NIC MTU တူစေပါ။ OS bridge သို့မဟုတ် တခြား bypass path မရှိစေရပါ။ GRO/LRO/TSO စတဲ့ offload setting ကို NIC driver နှင့် official guide အတိုင်း စစ်ဆေးပြီး လိုအပ်မှ ပြင်ပါ။

```bash
sudo ip link set ens192 up
sudo ip link set ens224 up
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo suricata -c /etc/suricata/suricata.yaml --af-packet
```

Foreground run နဲ့ စမ်းပါ။ NIC names ကို ကိုယ့် lab အတိုင်း ပြောင်းပါ။ Service command မှာ interface တစ်ခုတည်း override မလုပ်ထားကြောင်း systemctl cat suricata ဖြင့် စစ်ပါ။ Client ကနေ server ကို ping နဲ့ approved TCP service စမ်းပါ။

Step 4: Foreground process ကို Ctrl+C ဖြင့် ရပ်ပါ။ Interface နှစ်ခုစလုံး copy-mode: ips ပြောင်းပါ။ Active ruleset ထဲမှာ မလိုအပ်တဲ့ drop/reject rules မရှိကြောင်း စစ်ပါ။ Lab-only drop rule ကို ထည့်ပြီး config test နဲ့ foreground start ပြန်လုပ်ပါ။

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo suricata -c /etc/suricata/suricata.yaml --af-packet
```

Step 5: Dashboard သို့မဟုတ် EVE JSON မှာ alert action ကို စစ်ပါ။

```bash
sudo tail -n 1000 /var/log/suricata/eve.json | jq 'select(.event_type=="alert" and .alert.signature_id==1000002) | {timestamp,src_ip,dest_ip,action:.alert.action}'
```

Ping fail ဖြစ်ပြီး blocking alert တွေ့ရပါမယ်။ Approved TCP service ဆက်သုံးနိုင်ကြောင်း စစ်ပါ။ Alert action နဲ့ actual connectivity နှစ်ခုစလုံး စစ်ပါ။

Step 6: Rollback စမ်းပါ။ Drop rule ကို ပြန် disable လုပ်ပြီး config test နှင့် restart လုပ်ပါ။ Forwarding failure ဖြစ်လျှင် ကြိုတင်စီထားတဲ့ bypass path သို့ console/network team မှ ပြန်ချိတ်ရပါမယ်။ Suricata ရပ်လိုက်ရုံဖြင့် inline connection ပြန်ကောင်းမယ်လို့ မယူဆပါနှင့်။ Backup ထဲက IDS config ကို ပြန်ယူပြီး passive mirror topology သို့ ပြန်ထားပါ။

<a name="uat-tests"></a>

## UAT Test Cases

| ID | Test | Expected result |
|---|---|---|
| UAT-01 | Passive IDS ping | Ping OK + alert |
| UAT-02 | Inline tap forwarding | Ping / approved TCP OK |
| UAT-03 | Inline IPS lab drop | Ping blocked + action evidence |
| UAT-04 | Legitimate service | Approved service OK |
| UAT-05 | Stop sensor | Actual outage/bypass behavior recorded |
| UAT-06 | Rollback | Connectivity and IDS visibility restored |

Test date၊ version၊ tester၊ evidence၊ pass/fail နဲ့ approval ကို မှတ်တမ်းတင်ပါ။ ဒီ test တွေကို lab/UAT မှာ မစမ်းရသေးပါ။ Production မှာ တိုက်ရိုက် မသုံးရပါ။

[IPS inline configuration reference](https://docs.suricata.io/en/suricata-8.0.0/ips/setting-up-ipsinline-for-linux.html)


---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 05 — IDS Lab](../05-ids-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 07 — Web Dashboard & SIEM Integration](../07-siem-integration/README.md) →

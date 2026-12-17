# Phase 01 — Fundamentals

[Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 02 — Installation](../02-installation/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Overview](#overview)
- [IDS, IPS & NSM](#modes)
- [Architecture](#architecture)
- [Traffic Visibility](#visibility)
- [Detection vs Prevention](#detection-prevention)
- [Lab to Production](#learning-path)

<a name="overview"></a>

## Overview

Suricata က packet capture၊ protocol parsing၊ stream reassembly နဲ့ rule matching လုပ်ပြီး event တွေ ထုတ်ပေးတဲ့ engine ပါ။ Firewall ကို အစားထိုးတာမဟုတ်ဘဲ traffic inspection ကို ဖြည့်စွက်ပေးတာ ဖြစ်ပါတယ်။

<a name="modes"></a>

## IDS, IPS & NSM

- IDS: SPAN/TAP ကနေ traffic copy ရယူပြီး alert ထုတ်တယ်။ Traffic ကို မပိတ်ဘူး။
- IPS: Traffic ဖြတ်သန်းတဲ့လမ်းကြောင်းမှာ inline ထားပြီး drop rule နဲ့ ပိတ်နိုင်တယ်။
- NSM: DNS၊ TLS၊ HTTP၊ flow စတဲ့ network metadata ကို သိမ်းပြီး incident investigation အတွက် သုံးတယ်။

<a name="architecture"></a>

## Architecture

<img src="../assets/architecture.svg" alt="Passive IDS placement" width="960" />

<a name="visibility"></a>

## Traffic Visibility

HTTPS traffic ကို အလိုအလျောက် decrypt မလုပ်ပါ။ ရနိုင်တဲ့ TLS metadata နဲ့ flow ကိုသာ အဓိကမြင်ရပြီး payload visibility က deployment နဲ့ encryption အခြေအနေပေါ် မူတည်ပါတယ်။ SPAN port မှာ packet loss ရှိရင် detection လည်း လွတ်နိုင်ပါတယ်။


<a name="detection-prevention"></a>

## Detection vs Prevention

IDS (Intrusion Detection System) က network traffic ထဲမှာ သတ်မှတ်ထားတဲ့ pattern နဲ့ ကိုက်ညီတဲ့ activity ကို ရှာဖွေပြီး alert ထုတ်ပါတယ်။ IPS (Intrusion Prevention System) က အဲဒီ traffic ကို ဖြတ်သန်းနေစဉ် စစ်ပြီး သတ်မှတ်ထားတဲ့ rule အရ drop လုပ်နိုင်ပါတယ်။ NSM (Network Security Monitoring) က connection၊ protocol metadata နှင့် event တွေကို စုဆောင်းပြီး investigation လုပ်နိုင်စေတာပါ။

| အချက် | IDS | IPS |
|---|---|---|
| Network path | SPAN/TAP copy | Inline |
| Rule action | alert | alert / drop |
| Detection | ရှိ | ရှိ |
| Prevention | Sensor က မပိတ်နိုင် | Matching packet/flow ကို ပိတ်နိုင် |
| Failure impact | Visibility ဆုံးရှုံးနိုင် | Forwarding ရပ်နိုင် |
| False positive | Analyst စစ်ဆေးရ | Legitimate traffic ပိတ်နိုင် |

Detection ဆိုတာ အန္တရာယ်ဖြစ်နိုင်တဲ့ traffic ကို သိရှိတာပါ။ Alert တက်တိုင်း တကယ် attack ဖြစ်တယ်လို့ မယူဆရပါ။ False positive ဆိုတာ ပုံမှန် traffic ကို threat လို့ မှားသတ်မှတ်တာ၊ false negative ဆိုတာ တကယ် threat ဖြစ်ပေမယ့် detection မရတာ ဖြစ်ပါတယ်။

ဥပမာ ICMP echo request ကို lab rule နဲ့ သတ်မှတ်ရင် IDS မှာ ping ဆက်အောင်မြင်ပြီး alert တက်ပါတယ်။ IPS inline တွင် အဲဒီ rule ကို drop အဖြစ်သတ်မှတ်ပြီးမှ ping ပိတ်နိုင်ပါတယ်။ ICMP တိုင်းဟာ attack မဟုတ်လို့ ဒီ rule ကို production မှာ တိုက်ရိုက်မသုံးပါနဲ့။

<a name="learning-path"></a>

## Lab to Production

1. Phase 02–04 မှာ installation၊ configuration၊ rule syntax အရင်လေ့လာပါ။
2. Phase 05 မှာ passive IDS detection စမ်းပါ။ Dashboard မှာ alert ရောက်ကြောင်း Phase 07 အတိုင်း စစ်ပါ။
3. Phase 06 မှာ isolated network နှစ်ခုကြား inline forwarding စမ်းပြီး approved rule တစ်ခုကို drop ပြောင်းပါ။
4. UAT မှာ service regression၊ peak traffic၊ false-positive review၊ failure နဲ့ rollback test လုပ်ပါ။
5. Phase 08 မှာ production change approval ရပြီးမှ rollout လုပ်ပါ။

[IDS Lab](../05-ids-lab/README.md) · [IDS to IPS Lab](../06-ips-lab/README.md)


---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 02 — Installation](../02-installation/README.md) →

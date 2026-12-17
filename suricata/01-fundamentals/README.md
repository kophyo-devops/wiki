# Phase 01 — Fundamentals

[Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 02 — Installation](../02-installation/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Overview](#overview)
- [IDS, IPS & NSM](#modes)
- [Architecture](#architecture)
- [Traffic Visibility](#visibility)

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

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 02 — Installation](../02-installation/README.md) →

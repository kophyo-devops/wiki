# Phase 01 — Fundamentals

Suricata က packet capture၊ protocol parsing၊ stream reassembly နဲ့ rule matching လုပ်ပြီး event တွေ ထုတ်ပေးတဲ့ engine ပါ။ Firewall ကို အစားထိုးတာမဟုတ်ဘဲ traffic inspection ကို ဖြည့်စွက်ပေးတာ ဖြစ်ပါတယ်။

- IDS: SPAN/TAP ကနေ traffic copy ရယူပြီး alert ထုတ်တယ်။ Traffic ကို မပိတ်ဘူး။
- IPS: Traffic ဖြတ်သန်းတဲ့လမ်းကြောင်းမှာ inline ထားပြီး drop rule နဲ့ ပိတ်နိုင်တယ်။
- NSM: DNS၊ TLS၊ HTTP၊ flow စတဲ့ network metadata ကို သိမ်းပြီး incident investigation အတွက် သုံးတယ်။

<img src="../assets/architecture.svg" alt="Passive IDS placement" width="960" />

HTTPS traffic ကို အလိုအလျောက် decrypt မလုပ်ပါ။ ရနိုင်တဲ့ TLS metadata နဲ့ flow ကိုသာ အဓိကမြင်ရပြီး payload visibility က deployment နဲ့ encryption အခြေအနေပေါ် မူတည်ပါတယ်။ SPAN port မှာ packet loss ရှိရင် detection လည်း လွတ်နိုင်ပါတယ်။

[မာတိကာ](../README.md)

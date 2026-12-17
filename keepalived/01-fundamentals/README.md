# Phase 01 — VRRP Fundamentals

[မာတိကာ](../README.md#toc) · [Configuration →](../03-configuration/README.md)

## Architecture

<img src="../assets/vrrp-failover.svg" alt="VRRP failover topology" width="960" />

VIP သည် client အသုံးပြုမည့် တည်ငြိမ်သော IP ဖြစ်ပြီး node နှစ်စက်၏ physical IP များနှင့် မတူရပါ။ VRRP router ID (VRID) က တူညီသော virtual router group ကို ခွဲခြားပေးပါတယ်။ Priority မြင့်သော healthy node က MASTER/ACTIVE ဖြစ်နိုင်ပြီး BACKUP က advert ကို စောင့်ကြည့်ပါတယ်။ MASTER မရတော့ခြင်း သို့မဟုတ် health check fail ဖြစ်ခြင်းကြောင့် VIP ကို BACKUP က ရယူနိုင်ပါတယ်။

| Component | Lab example |
|---|---|
| LB01 | 192.168.50.10/24, priority 150 |
| LB02 | 192.168.50.11/24, priority 100 |
| VIP | 192.168.50.100/24 |
| VRID | 51 (same L2 network မှာ အခြား group နှင့် မတိုက်ရ) |
| Advert | 1 second (actual recovery time မဟုတ်) |

VRRP advert နှင့် gratuitous ARP က peer state နှင့် client/switch neighbor cache ပြောင်းလဲရန် အသုံးဝင်ပါတယ်။ Network partition ကြောင့် node နှစ်ခုလုံး MASTER ဖြစ်နိုင်တာကို split brain လို့ခေါ်ပါတယ်။ VRRP က distributed quorum/fencing မဟုတ်ပါ။ Critical data consistency အတွက် database cluster ရဲ့ own HA mechanism ကို သုံးရပါမယ်။

## Failover and failback

Failover ဆိုတာ active node ပျက်ရင် backup က VIP ရယူတာ။ Failback က အရင် node ပြန်ကောင်းလာတဲ့အခါ VIP ပြန်ရွှေ့တာပါ။ Preemption default ကြောင့် higher priority node ပြန်ကောင်းလျှင် VIP ပြန်ယူနိုင်ပါတယ်။ nopreempt ကို BACKUP initial state နဲ့ သုံးရင် healthy current MASTER ကို အလိုအလျောက် မဖြုတ်ဘဲ ထားနိုင်ပါတယ်။ Actual recovery ကို test ဖြင့်တိုင်းပါ။

## Limitations

VIP ရွှေ့တာနဲ့ existing TCP sessions မပြောင်းရွှေ့နိုင်ပါ။ Client retry/reconnect လိုနိုင်ပါတယ်။ Same subnet၊ virtual switch security/ARP policy နှင့် firewall ကို စစ်ပါ။ Cloud network တွေမှာ floating IP support သီးခြားလိုနိုင်ပါတယ်။

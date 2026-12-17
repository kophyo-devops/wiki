# 02 — Installation by OS

[← Fundamentals](../01-fundamentals/README.md) · [မာတိကာ](../README.md#toc) · [Configuration →](../03-configuration/README.md)

Keepalived ကို တင်မယ့် OS version အလိုက် အောက်က Guide ကို ရွေးပါ။ Linux VM နှစ်လုံးကို အသုံးပြုမယ့် VRRP lab အတွက် node နှစ်လုံးလုံးမှာ သက်ဆိုင်ရာ package repository နဲ့ service configuration ကို သီးသန့်စစ်ဆေးပါ။

| OS | Installation Guide | အသုံးပြုနိုင်မှု |
|---|---|---|
| Ubuntu 24.04 LTS | [APT Installation](./ubuntu/24.04-lts/README.md) | Native Keepalived |
| Ubuntu 26.04.1 LTS | [APT Installation](./ubuntu/26.04.1-lts/README.md) | Native Keepalived |
| Oracle Linux 7 | [YUM Installation](./oracle-linux/7/README.md) | Legacy lab |
| Oracle Linux 9.3 | [DNF Installation](./oracle-linux/9.3/README.md) | အဟောင်း update level |
| Windows 10/11 | [Linux VM & client test](./windows/README.md) | Native Keepalived မရ |
| Windows Server | [Linux VM / Windows HA alternatives](./windows-server/README.md) | Native Keepalived မရ |

OS တစ်ခုရဲ့ package repository ကို တခြား release နဲ့ မရောပါနဲ့။ Production မှာ supported update level နဲ့ security patches ကို ဦးစားပေးပါ။ Windows HA alternatives တွေက Keepalived VRRP ကို native install လုပ်တာ မဟုတ်ပါဘူး။

Installation ပြီးရင် [03 — Configuration & health check](../03-configuration/README.md) အတိုင်း VRRP, VIP နဲ့ service health check ကို ပြင်ဆင်ပြီး [04 — Lab & UAT](../04-uat/README.md) မှာ Failover/Failback စမ်းသပ်ပါ။ လက်တွေ့ VM မှာ Installation နဲ့ UAT ကို မစမ်းသပ်ရသေးပါ။

[← 01 Fundamentals](../01-fundamentals/README.md) · [03 Configuration →](../03-configuration/README.md)

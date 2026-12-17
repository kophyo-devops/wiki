![Keepalived representative icon](../assets/project-icons/network.svg)

# Keepalived — High Availability & Virtual IP

Keepalived က Linux မှာ VRRP သုံးပြီး Virtual IP (VIP) တစ်ခုကို လက်ရှိအလုပ်လုပ်နေတဲ့ node ဆီ ချိတ်ပေးတဲ့ open-source daemon ဖြစ်ပါတယ်။ HAProxy/NGINX က traffic ဖြန့်ဝေပြီး Keepalived က load balancer node ပျက်တဲ့အခါ VIP ကို နောက် node ဆီ ရွှေ့ပေးပါတယ်။ LVS/IPVS load balancing လည်း Keepalived က စီမံနိုင်ပေမဲ့ ဒီ guide က VRRP အပိုင်းကို ဦးစားပေးပါတယ်။

<img src="./assets/vrrp-failover.svg" alt="Keepalived VRRP primary and backup VIP migration" width="960" />

*VM lab အတွက် သဘောတရားပုံ၊ actual screenshot မဟုတ်ပါ။*

<a name="toc"></a>

## မာတိကာ (Table of Contents)

- [01 — Fundamentals & architecture](./01-fundamentals/README.md)
- [02 — Installation by OS](./02-installation/README.md)
- [03 — Configuration & health check](./03-configuration/README.md)
- [04 — Lab, UAT & failover](./04-uat/README.md)
- [05 — Production, troubleshooting & handover](./05-production/README.md)

<a name="platforms"></a>

## Installation by OS

| Platform | Guide | အသုံးပြုနိုင်မှု |
|---|---|---|
| Ubuntu 24.04 LTS | [Installation](./02-installation/ubuntu/24.04-lts/README.md) | Native Keepalived |
| Ubuntu 26.04.1 LTS | [Installation](./02-installation/ubuntu/26.04.1-lts/README.md) | Native Keepalived |
| Oracle Linux 7 | [Installation](./02-installation/oracle-linux/7/README.md) | Native Keepalived |
| Oracle Linux 9.3 | [Installation](./02-installation/oracle-linux/9.3/README.md) | Native Keepalived |
| [Windows 10/11](./02-installation/windows/README.md) | Linux VM နှင့် client test | Native Keepalived မရ |
| [Windows Server](./02-installation/windows-server/README.md) | Linux VM / Windows HA alternative | Native Keepalived မရ |

Ubuntu 24.04 LTS နှင့် 26.04.1 LTS ကို package repository မရောဘဲ သက်ဆိုင်ရာ release အလိုက်တင်ပါ။ Oracle Linux 7 က Extended Support ဖြစ်ပြီး Oracle Linux 9.3 က အဟောင်း update level ဖြစ်ပါတယ်။ Legacy lab အတွက်သာ အခြေခံထားပြီး production မှာ supported/patched update level သုံးပါ။ OS version နဲ့ Keepalived package version ကို သီးခြားစစ်ပါ။

Keepalived service မှာ native Web Admin Dashboard မပါပါ။ systemd logs၊ ip address၊ VRRP packets နှင့် monitoring tool တို့ကနေ စစ်ဆေးနိုင်ပါတယ်။ HAProxy Stats UI က HAProxy ရဲ့ backend health ကို ပြတာဖြစ်ပြီး VIP owner ကို အစားမထိုးပါ။

ဒီ guide ကို official documentation နှင့် package references ကို အခြေခံရေးထားပြီး actual VM များတွင် မစမ်းသပ်ရသေးပါ။ UAT အောင်မြင်ပြီး approval ရမှ production သို့တင်ပါ။

[HAProxy guide](../ha_proxy/Readme.md) · [NGINX guide](../nginx/Readme.md) · [Wiki root](../Readme.md)

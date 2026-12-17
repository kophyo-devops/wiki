![Suricata representative icon](../assets/project-icons/shield-check-header.svg)

# Suricata — လေ့လာရန်နှင့် အသုံးပြုရန် လမ်းညွှန်

Suricata က OISF ရဲ့ open-source network security engine ဖြစ်ပါတယ်။ Network packet တွေကို စစ်ဆေးပြီး သတ်မှတ်ထားတဲ့ rule နဲ့ ကိုက်ညီရင် alert ထုတ်ပေးနိုင်သလို inline IPS အနေနဲ့ traffic ကိုလည်း ပိတ်နိုင်ပါတယ်။ IDS၊ IPS နဲ့ Network Security Monitoring (NSM) အတွက် အသုံးပြုပါတယ်။

<img src="./assets/architecture.svg" alt="Suricata IDS architecture" width="960" />

<a name="suricata-toc"></a>

## မာတိကာ (Table of Contents)

| အပိုင်း | အကြောင်းအရာ |
|---|---|
| [01 — Fundamentals](./01-fundamentals/README.md) | IDS၊ IPS၊ NSM နှင့် traffic visibility |
| [02 — Installation](./02-installation/README.md) | Ubuntu VM၊ Windows Native၊ Docker Desktop နှင့် Docker Engine |
| [02 — Docker Compose Deployment](./02-installation/docker/README.md) | Lab / UAT / Production၊ image promotion၊ hardening နှင့် rollback |
| [03 — Configuration](./03-configuration/README.md) | HOME_NET၊ AF_PACKET၊ EVE JSON |
| [04 — User Guide](./04-user-guide/README.md) | Rules၊ alerts၊ log analysis |
| [05 — IDS Lab](./05-ids-lab/README.md) | ကိုယ်ပိုင် VM lab မှာ detection စမ်းသပ်ခြင်း |
| [06 — IPS Lab](./06-ips-lab/README.md) | Inline mode၊ drop rules၊ rollback |
| [07 — Web Dashboard & SIEM Integration](./07-siem-integration/README.md) | EVE JSON၊ log forwarding၊ dashboard |
| [07 — Clear NDR Community](./07-siem-integration/clear-ndr/README.md) | Web UI၊ ruleset management၊ Docker Lab / UAT / Production |
| [08 — Production](./08-production/README.md) | Network placement၊ tuning၊ availability၊ operations |
| [Final Project](./final-project/README.md) | VM-based deployment နှင့် acceptance test |

ဒီ version က ပထမအဆင့် draft ဖြစ်ပါတယ်။ Ubuntu 24.04 LTS VM ကို အခြေခံထားပြီး configuration နမူနာတွေကို လက်တွေ့ lab မှာ မစမ်းသပ်ရသေးပါဘူး။ ပုံတွေက repo ထဲက diagram ဖြစ်ပြီး live screenshot မဟုတ်ပါ။ ကိုယ်ပိုင်ခွင့်ပြုထားတဲ့ network မှာသာ စမ်းပါ။

[Repository မာတိကာ](../Readme.md) · [Official documentation](https://docs.suricata.io/en/suricata-8.0.4/quickstart.html)

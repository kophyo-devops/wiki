[Docker](../README.md) · [Installation and Configuration](../Installation%20and%20Configuration/README.md) · [Helpdesk Lab](project/README.md)

# Docker ကို အခြေခံကနေ Production အထိ လေ့လာမယ်

Server တစ်လုံးပေါ်မှာ NGINX နှစ်ခု ဘယ်လိုထားမလဲဆိုတာကနေ စမယ်။ နောက်ဆုံးမှာ Helpdesk ကို version အသစ်တင်တဲ့အခါ ဘယ်အချက်တွေကြည့်ပြီး ဆက်တင်မလဲ၊ ဘယ်အချိန်မှာ အဟောင်းပြန်တင်မလဲ ကိုယ်တိုင် ဆုံးဖြတ်ရပါမယ်။

**စဖတ်ရန်** · Docker တင်ပြီးသားဆိုရင် [Phase 01](01-fundamentals/README.md) ကို တန်းဝင်ပါ။ မတင်ရသေးရင် Phase 01 က ပုံကို အရင်ဖတ်ပြီး [Phase 02](02-installation/README.md) မှာ တင်ပါ။ ပြီးမှ ပထမ Lab ကို ပြန်လုပ်ပါ။

## အခြေခံနှင့် နေ့စဉ်သုံး command များ

| Phase | သင်ခန်းစာ | ကိုယ်တိုင်လုပ်ကြည့်ရမယ့်အရာ |
| --- | --- | --- |
| 01 | [Docker Fundamentals & Architecture](01-fundamentals/README.md) | Image တစ်ခုနဲ့ NGINX နှစ်ခု run ပြီး request ဘယ်ဆီရောက်လဲ ရှင်းပြနိုင်မယ်။ |
| 02 | [Installation & Configuration](02-installation/README.md) | Engine၊ Docker Desktop၊ Compose နဲ့ context မှန်မမှန် စစ်နိုင်မယ်။ |
| 03 | [Image & Container Management](03-containers/README.md) | Container ရပ်သွားရတဲ့အကြောင်းကို logs နဲ့ exit code ကနေ ရှာနိုင်မယ်။ |
| 04 | [Docker Networking](04-networking/README.md) | Service name နဲ့ ချိတ်ပြီး DNS၊ TCP နဲ့ HTTP အမှားတွေ ခွဲနိုင်မယ်။ |
| 05 | [Volume & Data Persistence](05-storage/README.md) | Container အသစ်ဆောက်ပြီး မူရင်း data ပြန်ဖတ်နိုင်မယ်။ |

## ကိုယ်တိုင် build လုပ်ပြီး service တွေ ချိတ်ကြမယ်

| Phase | သင်ခန်းစာ | ကိုယ်တိုင်လုပ်ကြည့်ရမယ့်အရာ |
| --- | --- | --- |
| 06 | [Dockerfile & Image Building](06-dockerfile/README.md) | Node.js app ကို non-root image အဖြစ် build ပြီး health စစ်နိုင်မယ်။ |
| 07 | [Docker Compose](07-compose/README.md) | NGINX နဲ့ app ကို Compose နဲ့တင်ပြီး 502 ကို ရှာတတ်မယ်။ |
| 08 | [Multi-Container Application](08-multi-container/README.md) | Next.js၊ NGINX၊ Node.js၊ PostgreSQL နဲ့ Redis ပါတဲ့ Helpdesk ကို run နိုင်မယ်။ |
| 09 | [Private Docker Registry](09-registry/README.md) | TLS နဲ့ login ဝင်ပြီး image push၊ pull နဲ့ digest စစ်နိုင်မယ်။ |

## လုံခြုံရေး၊ စောင့်ကြည့်ခြင်းနဲ့ CI/CD

| Phase | သင်ခန်းစာ | ကိုယ်တိုင်လုပ်ကြည့်ရမယ့်အရာ |
| --- | --- | --- |
| 10 | [Security & Hardening](10-security/README.md) | Permission၊ resource limit၊ secrets နဲ့ OpenBao သုံးပုံကို စစ်နိုင်မယ်။ |
| 11 | [Logging & Monitoring](11-monitoring/README.md) | Logs၊ PromQL နဲ့ Grafana ကို တွဲကြည့်ပြီး outage စစ်နိုင်မယ်။ |
| 12 | [CI/CD with Jenkins](12-cicd/README.md) | Test အောင်တဲ့ build ကို registry ပို့ပြီး deploy လုပ်မယ့် digest ထုတ်နိုင်မယ်။ |

## Production အတွက် လက်တွေ့စမ်းသပ်ခြင်း

| Phase | သင်ခန်းစာ | ကိုယ်တိုင်လုပ်ကြည့်ရမယ့်အရာ |
| --- | --- | --- |
| 13 | [Backup & Disaster Recovery](13-recovery/README.md) | Database သီးသန့်တစ်ခုထဲ restore ပြီး data နဲ့ ကြာချိန်ကို တိုင်းနိုင်မယ်။ |
| 14 | [High Availability & Scaling](14-ha/README.md) | Replica တိုးပြီး process နဲ့ host ပျက်တဲ့အခြေအနေ နှစ်မျိုး စမ်းနိုင်မယ်။ |
| 15 | [Production Deployment & Troubleshooting](15-production/README.md) | Release စစ်ဆေးတာ၊ ပြဿနာရှာတာနဲ့ rollback ကို အစအဆုံး လေ့ကျင့်နိုင်မယ်။ |

## Lab ကို ဘယ်နေရာမှာ လုပ်မလဲ

- Windows 11 မှာ Docker Desktop ရဲ့ Linux containers ကို သုံးပါ။ Phase 01–03 က တစ်ကြောင်းချင်း command တွေကို PowerShell မှာလည်း သုံးနိုင်တယ်။ Bash block တွေကို WSL Ubuntu ထဲမှာ run ပြီး repo ကို Linux home အောက်မှာ ထားပါ။
- Ubuntu VM မှာ Docker Engine နဲ့ Compose plugin သုံးပါ။ Phase 09 က registry trust နဲ့ Phase 14 က multi-host lab ကို သီးသန့် Linux VM မှာ စမ်းပါ။ Production host ပေါ်မှာ fault test မလုပ်ပါနဲ့။
- [Phase 02](02-installation/README.md) မှာ `LEARN` variable နဲ့ သုံးမယ့် tools သတ်မှတ်ထားတယ်။ Terminal အသစ်ဖွင့်တိုင်း repo root ကနေ `export LEARN="$PWD/docker/learning"` ပြန်လုပ်ပါ။
- ကိုယ့် PC နဲ့ VM မှာ `127.0.0.1` က သီးခြားစီပါ။ VM က Helpdesk ကို PC browser မှာ ကြည့်ဖို့ PC ကနေ `ssh -N -L 18080:127.0.0.1:18080 user@lab-vm` သုံးပါ။ Username နဲ့ VM address ကို ပြောင်းပြီး SSH session ဖွင့်ထားပါ။
- နမူနာတွေမှာ lab data သာသုံးပါ။ Password၊ database dump၊ token နဲ့ internal address တွေ Git ထဲမထည့်ပါနဲ့။ Lab image tag တွေ ပြောင်းနိုင်လို့ release အတွက် စစ်ဆေးပြီးသား digest နဲ့ lockfile ကို မှတ်ထားပါ။

## အဆင့်တစ်ဆင့် ပြီးတိုင်း

အရင်ဆုံး ရလဒ်ကို ခန့်မှန်းပါ။ Command run ပြီး မတူရင် log ကြည့်ပါ။ အဖြေဖွင့်မကြည့်ခင် ကိုယ်တိုင် ပြန်ပြင်ကြည့်ပါ။ Phase 08 မှာ ဆောက်မယ့် [project](project/README.md) ကို Phase 10–15 မှာ ဆက်သုံးပါတယ်။

| မှတ်တမ်း | နမူနာ |
| --- | --- |
| စမ်းသပ်ချက် | API ရပ်ထားချိန်မှာ Homepage ရသေးလား |
| သက်သေ | အချိန်၊ HTTP status၊ log တစ်ကြောင်း၊ image digest |
| အကြောင်းရင်း | Static HTML ကို NGINX က ပေးနိုင်သေးပေမယ့် upstream မရှိတော့ဘူး |
| ပြန်ပြင်ပြီး အတည်ပြုချက် | `/ready` နဲ့ `/api/tickets` နှစ်ခုစလုံး ပြန်စစ်မယ် |

**ပြီးမြောက်မှု စစ်ရန်** · [Phase 15 ရဲ့ လက်တွေ့စာမေးပွဲ](15-production/README.md) မှာ backup ကနေ ပြန်ယူထားတဲ့ ticket အရေအတွက်၊ release ပြန်ဆုတ်ချိန်နဲ့ ပြဿနာရှာခဲ့တဲ့ မှတ်တမ်းကို ပြန်ပြနိုင်ရမယ်။

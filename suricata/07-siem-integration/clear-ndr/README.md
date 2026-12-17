# Clear NDR Community — Suricata Web Dashboard

[Suricata မာတိကာ](../../README.md) · [Phase 07 — SIEM Integration](../README.md) · [Phase 08 — Production](../../08-production/README.md)

Suricata ကိုယ်တိုင်မှာ Admin Dashboard မပါပါဘူး။ Clear NDR Community (ယခင် SELKS) က Suricata ရဲ့ detection engine၊ ruleset management၊ event search နဲ့ packet investigation ကို Web UI တစ်ခုအောက်မှာ စုစည်းပေးထားတဲ့ open-source NDR stack ပါ။

<img src="./assets/architecture.svg" alt="Clear NDR Community architecture and traffic flow" width="960" />

## မာတိကာ

| အပိုင်း | အကြောင်းအရာ |
|---|---|
| [01 — Lab](./lab/README.md) | Windows Docker Desktop + WSL2 PCAP lab၊ Ubuntu VM live capture၊ first login |
| [02 — UAT](./uat/README.md) | Dedicated Linux VM၊ SPAN/TAP၊ versioned compose၊ acceptance tests |
| [03 — Production](./production/README.md) | Internal TLS၊ network isolation၊ capacity၊ change control |
| [04 — Dashboard User Guide](./dashboard/README.md) | Scirius၊ EveBox၊ OpenSearch၊ Arkime၊ rule lifecycle |
| [05 — Operations](./operations/README.md) | Monitoring၊ backup၊ restore၊ upgrade၊ troubleshooting |
| [06 — Deployment scripts](./scripts/README.md) | Official Compose generation နှင့် release evidence |

## 1. Components

| Component | အလုပ် |
|---|---|
| Suricata | Packet ကို စစ်ပြီး EVE JSON security events ထုတ်ပေး |
| Scirius | Ruleset management၊ IDS events နှင့် investigation |
| OpenSearch | Event data index၊ search နှင့် retention |
| OpenSearch Dashboards | Network protocol events၊ charts နှင့် investigation |
| EveBox | Alert triage၊ event search |
| Arkime | Session/packet investigation; Suricata ထုတ်သည့် PCAP ရှိမှ raw packet ကြည့်နိုင် |
| Fluentd / ingestion services | Event များကို index ဆီ ပို့ပေး; release အလိုက် actual pipeline စစ်ရန် |
| PostgreSQL / RabbitMQ / worker services | Application data နှင့် background jobs (release အလိုက် generated stack ကို စစ်ရန်) |
| NGINX | Web UI reverse proxy၊ TLS |
| Grafana / VictoriaMetrics / OTel | Optional infrastructure monitoring |
 
## 2. Community နှင့် Enterprise

Community က ကိုယ်ပိုင် lab၊ security team evaluation၊ approved bounded single-site monitoring အတွက် အသုံးဝင်ပါတယ်။ Enterprise SLA၊ multi-sensor centralized management၊ HA၊ support နှင့် large-scale deployment တွေကို Community မှာ အလိုအလျောက် ရမယ်လို့ မယူဆရပါ။ Vendor ကိုယ်တိုင် Enterprise-scale deployments အတွက် commercial edition ကို ညွှန်းထားပါတယ်။ ဒီ Production runbook က Community ကို controlled environment မှာ တင်မယ့် engineering process ဖြစ်ပြီး commercial Enterprise features/support ကို အစားထိုးထားခြင်း မဟုတ်ပါ။

## 3. Platform & sizing

| | Lab | UAT | Production (initial sizing example only) |
|---|---|---|---|
| Platform | Windows WSL2 + Docker Desktop (experimental PCAP) / Ubuntu VM | Ubuntu 24.04 amd64 VM | Dedicated Ubuntu amd64 VM |
| CPU | 4–8 vCPU | 8 vCPU | 16+ vCPU |
| RAM | 12–16 GB | 16–32 GB | 32 GB+ |
| Disk | 100 GB SSD | 200–300 GB SSD | Measured retention + headroom |
| Capture | Dummy / PCAP / VM NIC | Dedicated monitor NIC | Dedicated SPAN/TAP NIC |
| Access | Local / isolated | Management VLAN | Restricted management VLAN / VPN |
| Data | Synthetic | Approved representative | Authorized production traffic |
| Change | Learning | Acceptance testing | Change ticket + rollback |

Vendor docs က amd64 နှင့် 2 cores / 9 GB memory ကို minimum အဖြစ် ဖော်ပြထားပါတယ်။ အထက်က sizing က planning example သာ ဖြစ်ပါတယ်။ Windows host ကို RAM 8 GB ပဲပေးထားရင် full stack မစမ်းသင့်ပါ။ Production sizing ကို PPS၊ flows၊ rules၊ OpenSearch growth နှင့် packet retention တိုင်းပြီးမှ အတည်ပြုပါ။

## 4. Docker Compose strategy

Clear NDR ရဲ့ official stamusctl က compatible stack configuration တွေကို ထုတ်ပေးပါတယ်။ ဒီ repo မှာ ကိုယ်တိုင် ခန့်မှန်းရေးထားတဲ့ service images နဲ့ compose.yml တစ်ခုကို vendor stack အဖြစ် မပေးထားပါ။ Environment အလိုက် profile၊ generation script နဲ့ full generated Compose ကို review လုပ်နည်း ထည့်ထားပါတယ်။ Vendor ရဲ့ file နာမည်က compose.yml ဖြစ်နိုင်ပြီး Docker Compose အတွက် docker-compose.yml နဲ့ အတူတူအသုံးပြုနိုင်ပါတယ်။ Generated file ကို rename လုပ်ပြီး stamusctl lifecycle မပျက်စေပါနဲ့။

2026-12-17 တွင် official releases/package မှ စစ်ဆေးတွေ့ရသော stable template 1.2.1 ကို baseline နမူနာထားပါတယ် (latest ဖြစ်နေမည်ဟု အာမမခံပါ)။ CLI binary ကို approved release အတိအကျနဲ့ checksum မှတ်ပါ။ Template version တစ်ခုတည်း pin လုပ်ရုံနဲ့ mutable image tag များ lock မဖြစ်ပါ။ UAT တွင် actual image IDs/digests၊ settings၊ rule hash၊ Compose manifest နှင့် migration test ကို သိမ်းပါ။ Production တွင် registry digest lock သို့မဟုတ် approved internal mirror အသုံးပြုပါ။

<img src="./assets/lifecycle.svg" alt="Lab to UAT to production release lifecycle" width="960" />

## 5. Security baseline

- First login မတိုင်မီ Web UI ကို isolated management network ဖြင့် ကာကွယ်ပါ။ Default account password အားလုံး ပြောင်းပါ။
- NGINX/TLS ကို entry point အဖြစ်ထားပါ။ Database၊ queue၊ search engine၊ raw packet viewer တို့ကို public internet ဆီ မဖွင့်ပါနှင့်။
- SPAN/TAP copy ကိုသာ passive IDS စစ်ပါ။ Inline IPS ကို ဒီ guide မှာ မလုပ်ပါ။
- PCAP၊ logs၊ passwords၊ generated config၊ private keys များကို Git မှာ မသိမ်းပါနှင့်။
- AI Chat/MCP optional integration ကို sensitive network အတွက် default off ထားပါ။ External LLM ဆီ event data ပို့မယ်ဆိုရင် privacy/security approval လိုပါမယ်။

## 6. Sources and status

- [Official getting started](https://docs.clearndr.io/docs/start/getting-started/)
- [Official production configuration](https://docs.clearndr.io/docs/guides/run-in-production/)
- [Official architecture](https://docs.clearndr.io/docs/category/architecture/)
- [Template release 1.2.1](https://github.com/StamusNetworks/stamusctl-templates/releases/tag/1.2.1) · [Template package](https://github.com/StamusNetworks/stamusctl-templates/pkgs/container/stamusctl-templates%2Fclearndr)
- [Community vs Enterprise](https://go.stamus-networks.com/clear-ndr-community)

Documentation နှင့် scripts ကို official references အရ ပြင်ဆင်ထားပါတယ်။ Actual host မှာ stack render၊ image pull၊ startup၊ traffic capture၊ UI login၊ UAT သို့မဟုတ် production acceptance မလုပ်ရသေးပါ။

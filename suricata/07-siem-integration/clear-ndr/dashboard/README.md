# 04 — Web Dashboard User Guide

[Clear NDR မာတိကာ](../README.md)

## 1. Dashboard ဘာကြည့်ရမလဲ

<img src="../assets/dashboard-workflow.svg" alt="Alert triage and rule management workflow" width="960" />

| UI | ဘာလုပ်မလဲ |
|---|---|
| Scirius | IDS alert ကို စစ်၊ SID/rule ရှာ၊ ruleset စီမံ |
| EveBox | Alert inbox၊ event detail၊ tag/triage (version အလိုက်) |
| OpenSearch Dashboards | DNS, TLS, HTTP, flows, statistics နှင့် charts |
| Arkime | Related session, packet details; PCAP ရှိမှ actual payload ရနိုင် |
| Grafana (optional) | Sensor/application/system metrics |

Browser မှ HTTPS management URL ကို သုံးပါ။ Menu နာမည်တွေ release အလိုက် ကွာနိုင်ပါတယ်။ Official UI screenshot reference: [User interfaces](https://docs.clearndr.io/docs/architecture/user-interfaces/). ဒီ repo ရဲ့ ပုံတွေက concept diagram ဖြစ်ပြီး actual screenshot မဟုတ်ပါ။

## Official Web UI screenshots

အောက်ကပုံတွေက Stamus Networks ရဲ့ official documentation မှ screenshot examples ဖြစ်ပါတယ်။ Release နှင့် actual data အလိုက် UI ကွာနိုင်ပါတယ်။ ကိုယ်တိုင် install/test လုပ်ထားတဲ့ screenshot မဟုတ်ပါ။

### Scirius — IDS event detail

<img src="https://docs.clearndr.io/assets/images/scirius-ui-event-b6c9c0f616ee6441540b193a9c99e751.png" alt="Scirius official IDS event detail" width="960" />

Timestamp, Detection Method, Source IP, Destination IP, Flow နှင့် Related Events ကို ဖတ်ပါ။

### OpenSearch Dashboards — Event analytics

<img src="https://docs.clearndr.io/assets/images/dashboards-da27ff86a74223810d7a040efbdd40db.png" alt="OpenSearch official dashboard example" width="960" />

Event count, time range, protocol breakdown နှင့် alert statistics ကို ကြည့်ပါ။

### EveBox — Alert list

<img src="https://docs.clearndr.io/assets/images/evebox-fa8129e9af2829fd0396d2e8b089a1f6.png" alt="EveBox official alerts list" width="960" />

Timestamp, source/destination နှင့် signature ဖြင့် triage လုပ်ပါ။

### Arkime — Sessions

<img src="https://docs.clearndr.io/assets/images/arkime-7863c774c6ddb0dc612deb34647a4b13.png" alt="Arkime official sessions view" width="960" />

Session timestamps, addresses, protocol, bytes နှင့် packets စစ်ပါ။

Image source: [Official Clear NDR UI documentation](https://docs.clearndr.io/docs/architecture/user-interfaces/). ပုံတွေကို official site မှ တိုက်ရိုက် embed လုပ်ထားလို့ internet access လိုနိုင်ပါတယ်။

## 2. First login & account

Official initial default clearndr/clearndr ကို isolated network မှာသာ ပထမဆုံးသုံးပါ။ Username → Account Settings → Change password. Admin account ကို နေ့စဉ် alert စစ်ဖို့ မသုံးဘဲ version မှာ ပံ့ပိုးတဲ့ user permissions အတိုင်း analyst account ခွဲပါ။ Role permission ကို login နှစ်ခုနဲ့ verify လုပ်ပါ။ Forgotten password ကို authorized operator က:

~~~bash
stamusctl compose ps --services
stamusctl compose exec scirius python3 /opt/scirius/manage.py changepassword clearndr
~~~

Service name / manage.py path ကို actual release နဲ့ စစ်ပါ။ Interactive password prompt ကို သုံးပါ။ Password ကို shell history/Git ထဲ မရေးပါနှင့်။

## 3. Alert investigation

Scirius landing page မှ time range သတ်မှတ်ပါ။ Probe/sensor, signature, severity, source IP, destination IP, protocol, flow_id နဲ့ filter ချပါ။ Alert detail မှ timestamp UTC, SID/rev, category, flow direction နှင့် asset owner စစ်ပါ။ Source IP တစ်ခုတည်းကြောင့် attacker ဟု မသတ်မှတ်ပါနှင့် (NAT/proxy/shared service ဖြစ်နိုင်)။

EveBox မှ alert ကို triage လုပ်ပြီး related events စစ်ပါ။ OpenSearch Dashboards မှ flow/protocol events ဖြင့် context ထပ်ရှာပါ။ Arkime မှ session/PCAP ရှိလျှင် authorized investigation အတွက် packet evidence စစ်ပါ။ HTTPS encrypted payload ကို decrypt လုပ်ထားခြင်းမရှိပါက content အပြည့်မမြင်ရပါ။

Case note example:
~~~text
Case ID: SOC-EXAMPLE-001
Timestamp UTC: ...
Sensor / interface: ...
Signature ID / revision: ...
Source / destination: ...
Evidence: related flow ID, logs, asset owner
Disposition: benign / suspicious / confirmed / unresolved
Action: ticket / escalation / approved rule tuning
~~~

## 4. Ruleset management

Scirius top bar → Suricata → Ruleset actions. Rule source / ruleset / action ကို release UI အတိုင်းရွေးပါ။ ET Open rules source လိုင်စင်နဲ့ network access စစ်ပါ။ Existing rule disable/enable, local rule import, ruleset build/deploy အဆင့်တွေကို version မှာရှိတဲ့ UI အတိုင်း လုပ်ပါ။ Button အမည်နဲ့ import method မကိုက်လျှင် installed Scirius help ကို စစ်ပါ။ Generated managed rules file ကို container ထဲမှာ တိုက်ရိုက်ပြင်တာ မလုပ်ပါနှင့်။

Lab-only local rule နမူနာ:

~~~text
alert icmp any any -> any any (msg:"LAB ICMP Echo Request"; itype:8; sid:1000001; rev:1;)
~~~

ဒီ SID က တခြား rule နဲ့ မထပ်ကြောင်း စစ်ပါ။ Lab ruleset မှာ ထည့်ပြီး build/deploy/reload လုပ်ပါ။ Authorized monitored IPv4 host ကို ping စမ်းပါ သို့မဟုတ် ICMP PCAP ကို readpcap လုပ်ပါ။ SID 1000001 alert ထွက်ကြောင်း Scirius + EVE JSON မှာ စစ်ပါ။ PCAP time range = All + probe name. No-ping control interval မှာ ဒီ SID အသစ် မထွက်ကြောင်း စစ်ပါ။ Production ruleset မှ lab rule ကို ဖယ်ပါ။

## 5. OpenSearch Dashboard

Left menu → OpenSearch Dashboards → available Suricata dashboards. Time range, data view/index, sensor filter ကို အရင်စစ်ပါ။ Protocol event ရှိပေမယ့် alert count zero ဖြစ်နိုင်ပါတယ်။ Discovery/search query မှ event_type, src_ip, dest_ip, alert.signature_id ကို သုံးပါ။ Field name/version mapping အတိုင်း လိုအပ်သလို ပြောင်းပါ။

Saved Objects export လုပ်ပြီးမှ Admin → System Settings → Kibana → Reset SN dashboards ကို စဉ်းစားပါ။ Reset က custom dashboards တွေကို ဖျက်နိုင်လို့ approval + backup မရှိဘဲ မနှိပ်ပါနှင့်။

## 6. Optional monitoring and AI

Grafana ကို enable လုပ်ထားရင် /grafana/ မှ infrastructure metrics, application logs, Suricata EVE overview ကြည့်နိုင်ပါတယ်။ OTel/VictoriaMetrics configuration နဲ့ password policy ကို UAT မှာစမ်းပါ။ AI Chat / MCP မှ security data ကို external model ထံ ပို့နိုင်တာကြောင့် sensitive network အတွက် default disable ထားပါ။

Sources: [UI architecture](https://docs.clearndr.io/docs/architecture/user-interfaces/) · [Password & dashboards](https://docs.clearndr.io/docs/start/common-operations/) · [Ruleset operations](https://docs.clearndr.io/docs/guides/run-in-production/).

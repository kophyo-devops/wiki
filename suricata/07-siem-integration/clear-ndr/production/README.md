# 03 — Production Deployment (Community)

[Clear NDR မာတိကာ](../README.md) · [Operations](../operations/README.md)

ဒီ runbook က Community edition ကို approved single-site environment မှာ တာဝန်ယူစီမံဖို့ ဖြစ်ပါတယ်။ Commercial Clear NDR Enterprise support၊ HA၊ centralized distributed sensor management ကို မပေးနိုင်ပါ။ Critical infrastructure အတွက် support model, RTO/RPO, throughput, compliance အတည်ပြုပြီးမှ edition ရွေးပါ။

## 1. Architecture & sizing

<img src="../assets/architecture.svg" alt="Passive monitoring design" width="960" />

Production traffic က Firewall / Switch မှ application ဆီသွားပါတယ်။ Switch SPAN/TAP copy ကို sensor VM ရဲ့ monitor NIC ဆီပို့တာဖြစ်လို့ Suricata down ဖြစ်လျှင် traffic inline မပိတ်ဘဲ detection gap ဖြစ်ပါမယ်။ Management NIC မှ UI/admin access ခွင့်ပြုပါ။ Monitor NIC မှာ IP/default route မထားခြင်းကို network policy အတိုင်း စစ်ပါ။

Capacity worksheet: peak Gbps/PPS, concurrent flows, monitored VLANs, rule count, event GB/day, PCAP GB/day, search query concurrency, retention days, RTO/RPO. ဥပမာ index growth 30 GB/day × 15 days = 450 GB; 30% headroom ထည့်လျှင် 585 GB (PCAP/backup/OS မပါ)။ 1 Gbps sustained full capture က theoretical 10.8 TB/day ဖြစ်နိုင်လို့ full packet retention ကို သီးခြားတွက်ပါ။ Sample sizing ကို guaranteed throughput မယူဆပါနှင့်။

## 2. Pre-change

- UAT sign-off, owner, maintenance window, topology, alert thresholds, previous release backup.
- Dedicated Linux VM, Docker Engine, internal DNS/NTP, management firewall/VPN.
- Approved image digests, supported template, known schema migrations and rollback.
- Internal CA TLS cert SAN matching the FQDN; secret storage; no default credentials.
- Data retention, access policy and off-host encrypted backup.

## 3. Generate and review before start

~~~bash
cd suricata/07-siem-integration/clear-ndr
cp production/profile.env.example production/profile.env
nano production/profile.env
bash scripts/init-stack.sh production/profile.env /opt/clearndr/production
bash scripts/inspect-compose.sh /opt/clearndr/production
cd /opt/clearndr/production
~~~

/opt directory ကို အရင်ဆုံး authorized operator ပိုင် directory အဖြစ် provision လုပ်ပါ။ Profile values အားလုံး actual environment အတိုင်း ပြင်ပါ။ New install အတွက်သာ init လုပ်ပါ။ Running instance ကို overwrite မလုပ်ပါနှင့်။ CLI/template/rules/image identity ကို UAT record နဲ့ verify ပါ။ Vendor template service list ကို မပြင်ဘဲ generated Compose ထဲက actual permissions, ports, volumes, restart policy နှင့် healthchecks ကို စစ်ပါ။ Docker daemon access ဟာ root-equivalent ဖြစ်နိုင်လို့ operators သာ ခွင့်ပြုပါ။

## 4. Internal TLS

Internal DNS နမူနာ ndr.example.internal → management IP. CA မှ issue လုပ်ထားတဲ့ cert chain နဲ့ key ကို /etc/clearndr/tls အောက်မှာ provision လုပ်ပါ။ Private key permissions ကို NGINX container user/UID အတွက် လိုသလောက်ပဲပေးပါ။

~~~bash
openssl x509 -in /etc/clearndr/tls/ndr.crt -noout -subject -issuer -dates -ext subjectAltName
stamusctl config set \
  nginx.ssl.enabled=true \
  nginx.ssl.folder=/etc/clearndr/tls \
  nginx.ssl.certname=ndr.crt \
  nginx.ssl.keyname=ndr.key
~~~

Config set ပြီးနောက် selected CLI version က setting apply/render ဘယ်လိုလုပ်လဲ --help နှင့် စစ်ပါ။ Generated manifest/cert mounts အတည်ပြုပါ။ UAT မှာ test မလုပ်ဘဲ certificate path မပြောင်းပါနှင့်။ Certificate/private key တူမတူ openssl public key compare နဲ့ စစ်ပါ။ Management client က internal CA ကို trust လုပ်ရပါမယ်။

## 5. Security and data

Template keys အရ OpenSearch, RabbitMQ, dashboards direct ports, Arkime direct port ပိတ်ထားပါ။ Generated Compose မှာ NGINX အပြင် အခြား published ports ရှိမရှိ စစ်ပါ။ Host firewall တစ်ခုတည်းကို အားမကိုးဘဲ upstream ACL/management VLAN ကန့်သတ်ပြီး unauthorized client ကနေ ports test ပါ။ Default user နှင့် service credentials ကို vendor-supported procedure ဖြင့် rotate လုပ်ပြီး app connection secrets တွေကို sync လုပ်ပါ။ Direct backend API တွေ မဖွင့်ပါနှင့်။

OpenSearch data path ကို initial install မှာ data disk ဆီသတ်မှတ်ပါ။ Existing data path ပြောင်းခြင်းက data loss ဖြစ်စေနိုင်လို့ backup/migration မရှိဘဲ မလုပ်ပါနှင့်။ Heap 8g နမူနာသည် 32 GB+ VM အတွက်သာ starting point ဖြစ်ပြီး အခြား services နှင့် filesystem cache အတွက် memory ချန်ပါ။

~~~bash
stamusctl config get
# Example only: adjust retention before rollout, with policy approval.
stamusctl config set opensearch.ism.warm_min_index_age=7d \
  opensearch.ism.delete_min_index_age=15d
~~~

Retention rule ကို generated/index policy နဲ့ verify ပါ။ Existing indices သို့ policy apply ဖြစ်/မဖြစ် စစ်ပါ။ PCAP, Suricata logs, application logs, metrics နဲ့ backups က OpenSearch ISM policy နဲ့ မသက်ဆိုင်ပါ။ သီးခြား retention လိုပါတယ်။

## 6. Controlled start and validation

UAT-approved digests ကို enforce လုပ်ထားပြီး upstream firewall isolation, TLS, backups ready မှ start ပါ။

~~~bash
stamusctl compose up -d
stamusctl compose ps
stamusctl compose logs --tail 100
stamusctl compose exec suricata suricata -T -c /etc/suricata/suricata.yaml
docker stats --no-stream
df -h
~~~

Default login password ကို isolation အတွင်း ချက်ချင်းပြောင်းပါ။ Authorized client မှ:

~~~bash
curl --cacert /path/to/internal-ca.crt -I https://ndr.example.internal/
openssl s_client -connect ndr.example.internal:443 -servername ndr.example.internal -CAfile /path/to/internal-ca.crt -verify_hostname ndr.example.internal -verify_return_error </dev/null
~~~

HTTP 200/302 က UI reachable ဖြစ်ကြောင်းပဲ ပြပါတယ်။ TLS verification၊ user login၊ alert ingestion၊ ruleset identity၊ actual monitor NIC traffic၊ detection timestamp၊ OpenSearch health၊ storage နှင့် packet drop delta အကုန် စစ်ပါ။ User acceptance record မှာ evidence ထည့်ပါ။

## 7. Rules & monitoring

Production ruleset ကို daily automatic update မလုပ်ခင် policy သတ်မှတ်ပါ။ ဒီ profile က cron auto-update ကို off ထားပါတယ်။ Scirius Ruleset actions မှ recurring jobs ရှိမရှိ သီးသန့်စစ်ပါ။ UAT validation ပြီး approved source changes ကို maintenance window အတွင်း သုံးပါ။ Rule download အောင်ရုံနဲ့ sensor reload အောင်တာ မဟုတ်ပါ။ Rule count, SID, rule hash, reload result, detection test မှတ်ပါ။

Optional monitoring stack (Grafana, VictoriaMetrics, OTel) ကို UAT မှာ စမ်းပြီးမှ enable လုပ်ပါ။ Direct ports မဖွင့်ပါနှင့်။ Default Grafana admin password ပြောင်းပါ။ OTel Docker socket access ရှိလျှင် root-equivalent risk ကို review လုပ်ပါ။ External AI/MCP ကို approval မရှိဘဲ enable မလုပ်ပါနှင့်။

## 8. Go-live decision

PASS all UAT cases, approved change ticket, verified image/rules, backup restore success, capacity thresholds met, management exposure tested, monitoring and escalation ready. မပြည့်စုံရင် no-go. Passive IDS monitoring gap / false positives / packet drops / disk full / migration failure ဖြစ်လျှင် [Operations](../operations/README.md) rollback လုပ်ပါ။

Reference: [Vendor production guide](https://docs.clearndr.io/docs/guides/run-in-production/) · [Community vs Enterprise](https://go.stamus-networks.com/clear-ndr-community).

# 02 — UAT Deployment

[Clear NDR မာတိကာ](../README.md) · [Production](../production/README.md)

UAT က lab စမ်းသပ်ရုံမဟုတ်ပါ။ Production နဲ့ တူညီတဲ့ VM/monitoring topology၊ ruleset၊ event pipeline၊ UI access၊ backup/restore ကို အတည်ပြုတဲ့ environment ဖြစ်ပါတယ်။

## 1. Prerequisites

- Dedicated amd64 Ubuntu VM; Docker Engine + Compose plugin; curl, jq, tcpdump, openssl.
- Management NIC နှင့် monitoring NIC သီးသန့်။ SPAN/TAP source, VLAN, direction နှင့် peak traffic ကို network team အတည်ပြုရန်။
- Test CA certificate, internal DNS, separate operator/analyst accounts, test SIEM.
- Approved CLI artifact/hash, template version, image digest list, rule sources.
- No real production data without approval.

~~~bash
uname -m
docker version
docker compose version
free -h
df -h
ip -br link
ip -br addr
timedatectl
sysctl vm.max_map_count
~~~

OpenSearch bootstrap log က vm.max_map_count လိုအပ်ချက်ပြလျှင် actual release requirements ကို စစ်ပြီး dedicated Linux VM မှာ persistent sysctl ချိန်ပါ။ 262144 က အများသုံး baseline နမူနာ ဖြစ်ပါတယ်။

~~~bash
sudo sysctl -w vm.max_map_count=262144
printf 'vm.max_map_count=262144\n' | sudo tee /etc/sysctl.d/90-clearndr.conf
sudo sysctl --system
sudo tcpdump -ni ens192 -c 20
~~~

ens192 နမူနာကို actual monitor interface အစားထိုးပါ။ Packet မရသေးလျှင် stack မတင်မီ SPAN/TAP, vSwitch mapping နဲ့ VLAN စစ်ပါ။

## 2. Generate configuration

~~~bash
cd suricata/07-siem-integration/clear-ndr
cp uat/profile.env.example uat/profile.env
nano uat/profile.env
bash scripts/init-stack.sh uat/profile.env "$HOME/clearndr-uat"
bash scripts/inspect-compose.sh "$HOME/clearndr-uat"
cd "$HOME/clearndr-uat"
stamusctl config version
stamusctl config get
~~~

Generated Compose ထဲ host network/privileged containers, Docker socket, exposed ports, mounted data, restart policy, service versions စစ်ပါ။ Database / broker / OpenSearch ports ကို management network အပြင် မပေးပါနှင့်။ Firewall ကို Docker published port bypass အပါအဝင် external test ဖြင့် စစ်ပါ။ Passwords မပြောင်းမီ isolated network ထဲမှာသာ start ပါ။

~~~bash
stamusctl compose up -d
stamusctl compose ps
stamusctl compose logs --tail 100
stamusctl compose logs --tail 50 suricata
stamusctl compose exec suricata suricata -T -c /etc/suricata/suricata.yaml
~~~

Service names/config paths ကို generated release နှင့်စစ်ပါ။ One-shot setup job exit 0 က normal ဖြစ်နိုင်တယ်။ Running services unhealthy/restarting နေရင် UAT မအောင်ပါ။ Default password ပြောင်း၊ analyst account ခွဲပြီး [Dashboard Guide](../dashboard/README.md) အတိုင်း rule test လုပ်ပါ။

## 3. Acceptance matrix

| ID | Test | Expected / Evidence |
|---|---|---|
| UAT-01 | Render & images | Compose parse PASS; exact template and image digests recorded |
| UAT-02 | Sensor visibility | Expected VLAN/direction/packets received |
| UAT-03 | Positive detection | Authorized benign rule test; expected SID in EVE + Scirius |
| UAT-04 | Negative detection | Baseline traffic does not trigger the test signature |
| UAT-05 | Protocol visibility | DNS/HTTP/TLS metadata and flow available where applicable |
| UAT-06 | UI authentication | Default password invalid; roles and access reviewed |
| UAT-07 | TLS / firewall | Valid chain/SAN, only authorized UI access, backend ports blocked |
| UAT-08 | Load | Peak PPS, event latency, CPU/RAM/disk and packet drops within agreed limits |
| UAT-09 | Retention | Index rollover/delete and PCAP policy validated |
| UAT-10 | Restart | Reboot recovery, persisted data, detection gap measured |
| UAT-11 | Backup / restore | Separate isolated restore; accounts, rules, events and UI verified |
| UAT-12 | Upgrade / rollback | Migration and prior release recovery rehearsed |
| UAT-13 | Application regression | Passive mirror monitoring has no impact on service traffic |
| UAT-14 | SIEM / incident | Event mapping, timestamps, analyst escalation verified |

Record template: test ID, environment, version/digest, date/time UTC, expected, actual, evidence link, PASS/FAIL, owner, defects. Approved thresholds မရှိသေးလျှင် load test PASS မသတ်မှတ်ပါနှင့်။

## 4. Release promotion

UAT instance config ကို restricted storage မှာ archive လုပ်ပါ။ stamusctl version, template, effective image digests (not just tags), rules hash, config diff, TLS and retention policy၊ evidence သိမ်းပါ။ Production-specific hostname/NIC/HOME_NET/credentials ကို UAT secrets နဲ့ မရောပါနှင့်။ Approved digest manifest ကို Production pull ပြီး actual image inspect နဲ့ compare လုပ်ပါ။ Mutable tag ကို latest ထပ် pull ပြီး UAT approved ဟု မယူဆရပါ။ Schema migration/backup compatibility မသေချာလျှင် go-live မလုပ်ပါနှင့်။

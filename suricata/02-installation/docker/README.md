# Suricata — Docker Compose Deployment (Lab / UAT / Production)

[Phase 02 — Installation](../README.md) · [Phase 03 — Configuration](../../03-configuration/README.md) · [Phase 08 — Production](../../08-production/README.md)

ဒီလမ်းညွှန်က passive IDS sensor ကို Docker Compose နဲ့ တင်မယ့်ပုံစံပါ။ IPS inline deployment မဟုတ်ပါ။ Lab မှာ Docker Desktop သုံးနိုင်ပြီး UAT နဲ့ Production မှာ dedicated Linux VM သုံးပါမယ်။ Image တစ်ခုတည်းကို UAT မှာ စမ်းပြီး Production ဆီ promote လုပ်ပါမယ်။ 

## 1. Environment နဲ့ architecture

| | Lab | UAT | Production |
|---|---|---|---|
| Platform | Windows Docker Desktop / Linux | Ubuntu Linux VM | Dedicated Ubuntu Linux VM |
| Network | Compose bridge / container eth0 | SPAN/TAP copy / host network | SPAN/TAP copy / host network |
| Rule | Local ICMP | Approved candidate ruleset | UAT-approved ruleset |
| Image | Local build | Registry digest | Same tested digest |
| Restart | Manual | Unless stopped | Unless stopped |
| Alert destination | Local file | Test SIEM | Production SIEM |
| Exit gate | Positive/negative alert | Visibility, load, SIEM, rollback | Approved change and operational sign-off |

~~~text
Lab: Windows -> Docker Desktop -> [sensor eth0 <--> target]
                                      |
                                      v
                                    logs/

UAT / Production:
  Client <------ Firewall / Switch ------> Application
                         |
                    SPAN / TAP (copy)
                         |
                  Linux VM monitor NIC
                         |
                  Suricata container
                         |
                      EVE JSON
                         |
                  Log shipper -> SIEM
~~~

Monitoring NIC နဲ့ management NIC ကို ခွဲထားပါ။ Monitor NIC မှာ ပုံမှန်အားဖြင့် IP/default route မထားဘဲ switch / vSwitch မှ copy traffic ရောက်လာဖို့ network team နဲ့ ချိန်ပါ။ Promiscuous mode တစ်ခုတည်းဖွင့်ရုံနဲ့ mirror traffic ရမယ်လို့ မယူဆပါနဲ့။ Docker Desktop host network က Layer 4 သာ support လုပ်လို့ Windows physical NIC sensor အဖြစ် မသုံးပါနဲ့။

Sizing နမူနာ: Lab 2–4 vCPU / 4–8 GB RAM; UAT 4–8 vCPU / 8–16 GB RAM; Production ကို peak Mbps/Gbps, PPS, packet size, concurrent flows, ruleset နှင့် storage rate တိုင်းပြီး သတ်မှတ်ပါ။ ဒီတန်ဖိုးတွေက capacity guarantee မဟုတ်ပါ။

## 2. Files

~~~text
docker/
  Dockerfile
  .gitignore
  README.md
  lab/
    docker-compose.yml
    rules/local.rules
  uat/
    docker-compose.yml
    .env.example
  production/
    docker-compose.yml
    .env.example
~~~

Environment တစ်ခုချင်းစီမှာ setup လုပ်ရင် config/, rules/, logs/ နဲ့ .env (UAT/Production) လိုပါမယ်။ Config က တကယ်အသုံးပြုမယ့် image ထဲက full suricata.yaml နဲ့ supporting files ကို extract လုပ်တာပါ။ Minimal YAML အစား package defaults ကို ထိန်းထားပြီး လိုတဲ့ key တွေကိုသာ ပြင်ပါ။ Runtime files၊ PCAP၊ logs၊ environment-specific configuration တို့ကို Git ထဲ မတင်ပါနဲ့။ အဖွဲ့အစည်းရဲ့ protected config/artifact store မှာ release အလိုက် သိမ်းပါ။

| Compose setting | ဘာကြောင့် သုံးထားလဲ |
|---|---|
| cap_drop: ALL + cap_add | Packet capture အတွက် လိုအပ်တဲ့ capabilities ကိုသာ ထပ်ပေးရန် |
| no-new-privileges | Process privilege ထပ်မြင့်လာတာ ကန့်သတ်ရန် |
| read_only + tmpfs | Container root filesystem ကို read-only ထားပြီး runtime socket/temp အတွက်သာ writable area ပေးရန် |
| bind mounts | Config/rules read-only; event logs ကို host မှာ သိမ်းရန် |
| healthcheck | Unix socket က engine တုံ့ပြန်မှု ရှိ/မရှိ စစ်ရန် |
| restart / stop_grace_period | Crash ပြီး ပြန်တက်ရန်၊ graceful shutdown အချိန်ပေးရန် |
| json-file options | Docker stdout/stderr log အရွယ်အစား ထိန်းရန် |
| --init-errors-fatal | Rule initialization errors တွေကို လျစ်လျူမရှုရန် |

Sensor ကို root UID ဖြင့် run ထားပေမယ့် capability အားလုံး drop လုပ်ပြီး လိုတာသာ ပေးထားပါတယ်။ Full non-root capture ကို kernel/image/permissions အလိုက် သီးခြား စမ်းသပ်ရပါမယ်။ privileged mode, Docker socket mount, published ports မသုံးပါ။ Host networking နဲ့ NET_ADMIN သုံးထားလို့ Linux VM ကို dedicated sensor အဖြစ် သတ်မှတ်ထားပါ။ Healthcheck က sensor process responsiveness ကိုသာ ပြတာပါ။ Packet ရောက်မရောက်၊ packet drop နဲ့ SIEM ingestion ကို သီးသန့် စစ်ရပါမယ်။ Docker Compose က unhealthy ဖြစ်တာတစ်ခုတည်းကြောင့် အလိုအလျောက် restart မလုပ်ပါ။

## 3. Lab — Windows Docker Desktop

Docker Desktop ကို Linux containers mode, WSL 2 backend နဲ့ start လုပ်ပါ။ Repo ကို clone လုပ်ထားတဲ့ folder ကနေ PowerShell ဖွင့်ပါ။

~~~powershell
Set-Location suricata/02-installation/docker/lab
docker info --format '{{.OSType}}'
docker compose version
New-Item -ItemType Directory -Force config,logs,pcap | Out-Null
docker compose build sensor
docker run --rm suricata-enterprise:lab -V
docker create --name suricata-lab-init suricata-enterprise:lab
docker cp suricata-lab-init:/etc/suricata/. ./config/
docker rm suricata-lab-init
Test-Path .\config\suricata.yaml
notepad .\config\suricata.yaml
~~~

ပထမဆုံး setup အတွက်သာ config extract လုပ်ပါ။ ရှိပြီးသား config overwrite မလုပ်ပါနဲ့။ YAML ထဲ outputs → eve-log နဲ့ fast ကို enabled ထားပါ။ eve-log types မှာ alert, flow, stats ပါရပါမယ်။ stats enabled ဖြစ်ရပါမယ်။ run-as ကို default root mode နဲ့ကိုက်ညီကြောင်း စစ်ပါ။ ဒီ lab မှာ rule file ကို -S နဲ့ တိုက်ရိုက်သတ်မှတ်ထားပါတယ်။

~~~powershell
docker compose config --quiet
docker compose run --rm --no-deps sensor -T -c /etc/suricata/suricata.yaml --init-errors-fatal -S /rules/local.rules -l /var/log/suricata
docker compose up -d --no-build
docker compose ps
docker compose logs --tail=50 sensor
docker compose exec sensor ip -br address
~~~

Sensor healthy ဖြစ်ပြီး capture threads တက်မှ positive test လုပ်ပါ။

~~~powershell
docker compose exec sensor ping -4 -c 4 target
Get-Content .\logs\fast.log -Tail 10
Get-Content .\logs\eve.json -Tail 30 |
  ForEach-Object { $_ | ConvertFrom-Json } |
  Where-Object { $_.event_type -eq 'alert' -and $_.alert.signature_id -eq 1000001 }
~~~

Expected: ICMP echo request အတွက် SID 1000001 ထွက်ရပါမယ်။ Negative test အနေနဲ့ ICMP echo request မထုတ်ဘဲ sensor idle interval အတွင်း SID 1000001 အသစ်မထွက်ကြောင်း timestamps နဲ့ စစ်ပါ။ Ping success တစ်ခုတည်းနဲ့ detection အောင်မြင်ပြီလို့ မယူဆပါနဲ့။ Logs အဟောင်းနဲ့ မရောအောင် timestamp ကို မှတ်ပါ။

Linux lab ဆိုရင် အထက်က Docker commands အတူတူသုံးပါ။ Folder setup ကို mkdir -p config logs pcap၊ log ကြည့်တာကို tail -n 10 logs/fast.log လို့ ပြောင်းသုံးပါ။

PCAP analysis လုပ်ချင်ရင် Windows မှာ Wireshark နဲ့ ကိုယ်ပိုင် lab traffic capture လုပ်ပြီး pcap/sample.pcap ထဲ သိမ်းပါ။ Offline logs ခွဲထားပါ။

~~~powershell
New-Item -ItemType Directory -Force logs/offline | Out-Null
docker run --rm --network none -v "$($PWD.Path)/config:/etc/suricata:ro" -v "$($PWD.Path)/rules:/rules:ro" -v "$($PWD.Path)/pcap:/pcap:ro" -v "$($PWD.Path)/logs/offline:/output" suricata-enterprise:lab -c /etc/suricata/suricata.yaml -S /rules/local.rules -r /pcap/sample.pcap -l /output
Get-Content .\logs\offline\fast.log -Tail 10
docker compose down
~~~

## 4. Image release — build once, promote by digest

Lab image က learning အတွက် Ubuntu package ရဲ့ version ကို သုံးထားပါတယ်။ Enterprise release ကို CI/build host မှာ security-supported package version ရွေးပြီး base image digest, package versions, APT repository snapshot, SBOM, vulnerability scan နှင့် approval record သိမ်းပါ။ Dockerfile မှာ BASE_IMAGE argument ပါပါတယ်။ Package versions ကို lock လုပ်မထားသေးတာကြောင့် ဒီ template ကို reproducible build အပြည့်အစုံလို့ မယူဆပါနဲ့။

ကိုယ့် registry အမှန်ကို သတ်မှတ်ပါ။ အောက်က example.invalid က placeholder ပါ။

~~~bash
cd suricata/02-installation/docker
REGISTRY_IMAGE=registry.example.invalid/security/suricata
RELEASE=2026-12-r1
docker build --pull -t "$REGISTRY_IMAGE:$RELEASE" .
docker run --rm "$REGISTRY_IMAGE:$RELEASE" -V
docker run --rm "$REGISTRY_IMAGE:$RELEASE" --build-info
docker push "$REGISTRY_IMAGE:$RELEASE"
docker image inspect "$REGISTRY_IMAGE:$RELEASE" --format '{{json .RepoDigests}}'
~~~

Registry digest ကို release record မှာ မှတ်ပါ။ UAT/Production .env မှာ repository@sha256:... ပုံစံသုံးပါ။ latest tag မသုံးပါနဲ့။ Private registry login ကို deployment host credential store မှာ ထိန်းပါ။

## 5. UAT — Linux VM

Ubuntu 24.04 LTS Linux VM မှာ Docker Engine + Compose plugin, jq, tcpdump တင်ထားပါ။ Monitor NIC ကို network team နဲ့ အတည်ပြုပါ။

~~~bash
cd suricata/02-installation/docker/uat
umask 027
mkdir -p config rules logs evidence
cp -n .env.example .env
chmod 600 .env
nano .env
ip -br link
ip -br addr
~~~

.env ထဲမှာ approved image digest နဲ့ CAPTURE_IFACE တကယ်သုံးမယ့် interface ထည့်ပါ။ ဥပမာ ens192။ ရှိပြီးသား config ကို overwrite မလုပ်ပါနဲ့။ Deployment directory ကို dedicated operator account ပိုင်အောင်ထားပါ။

~~~bash
set -a
. ./.env
set +a
printf '%s\n' "$SURICATA_IMAGE" | grep -Eq '@sha256:[0-9a-f]{64}$' || { echo 'Approved digest required'; exit 1; }
ip link show "$CAPTURE_IFACE"
docker pull "$SURICATA_IMAGE"
docker create --name suricata-uat-init "$SURICATA_IMAGE"
docker cp suricata-uat-init:/etc/suricata/. ./config/
docker rm suricata-uat-init
sudo tcpdump -ni "$CAPTURE_IFACE" -c 20
~~~

tcpdump မှာ authorized test traffic ရောက်မရောက် စစ်ပါ။ Traffic မရှိလျှင် SPAN source/destination, vSwitch port group, VLAN tagging, NIC mapping စစ်ပါ။ Capture ကို စိတ်ကြိုက် network မှာ မလုပ်ပါနဲ့။

~~~bash
nano config/suricata.yaml
~~~

YAML ရဲ့ ရှိပြီးသား key တွေကို ပြင်ပါ။ HOME_NET ကို monitored networks အတိုင်း သတ်မှတ်ပါ။ EXTERNAL_NET ကို HOME_NET နဲ့ detection goal အတိုင်း စစ်ပါ။ AF_PACKET interface ကို CAPTURE_IFACE နဲ့ ကိုက်အောင်ထားပါ။ copy-mode / copy-iface မသုံးပါနဲ့ (passive IDS)။ EVE alert/flow/stats ကို enable လုပ်ပါ။ HTTP/TLS/DNS event policy ကို data privacy အတိုင်း ရွေးပါ။ Default log dir /var/log/suricata ဖြစ်ရပါမယ်။ Config test အောင်ရုံနဲ့ runtime memory/capture အောင်မြင်တာ မဟုတ်ပါ။

### Candidate ruleset

Rule update ကို running sensor ကနေ မလုပ်ဘဲ staging directory မှာ ထုတ်ပါ။ Approved source policy အတိုင်း ET Open သို့မဟုတ် organization ruleset သုံးပါ။

~~~bash
mkdir -p candidate
docker run --rm --entrypoint suricata-update \
  -v "$PWD/config:/etc/suricata:ro" \
  -v "$PWD/candidate:/var/lib/suricata" \
  "$SURICATA_IMAGE"
test -s candidate/rules/suricata.rules
cp candidate/rules/suricata.rules rules/suricata.rules
sha256sum rules/suricata.rules | tee evidence/rules.sha256
~~~

Rule source၊ download time၊ version၊ license၊ enabled/disabled policy နဲ့ hash ကို သိမ်းပါ။ Compose က -S နဲ့ ဒီ artifact တစ်ခုတည်း load လုပ်ပါမယ်။ Custom rules ရှိရင် reviewed artifact အဖြစ် merge လုပ်ပြီး SID conflict စစ်ပါ။ Lab ICMP rule ကို Production ruleset ထဲ မထည့်ပါနဲ့။ Temporary UAT test rule ထပ်ထည့်ရင် ဖယ်ပြီး final candidate ကို ပြန်စစ်ပါ။ Production မှာ promote မယ့် hash အတိအကျနဲ့ UAT final test လုပ်ပါ။

### Deploy

~~~bash
docker compose config --quiet
docker compose run --rm --no-deps sensor -T -c /etc/suricata/suricata.yaml --init-errors-fatal -S /rules/suricata.rules -l /var/log/suricata
docker compose up -d
docker compose ps
docker compose logs --tail=100 sensor
docker compose exec sensor suricatasc -c uptime /run/suricata/suricata-command.socket
docker compose exec sensor suricatasc -c iface-list /run/suricata/suricata-command.socket
sudo tail -n 2000 logs/eve.json | jq -c 'select(.event_type=="stats") | .stats.capture'
~~~

Config test fail ဖြစ်ရင် up မလုပ်ပါနဲ့။ Runtime မှာ capability/permission error ရှိရင် image/package config နဲ့ tmpfs path စစ်ပြီးမှ လိုအပ်တဲ့ permission ကို approve လုပ်ပါ။ privileged mode ပြောင်းပြီး ဖြေရှင်းတာ မလုပ်ပါနဲ့။

### UAT acceptance matrix

| ID | Test | Acceptance / Evidence |
|---|---|---|
| UAT-01 | Config/rules load | Test exit 0; no rule initialization error |
| UAT-02 | Monitor NIC visibility | Authorized test traffic capture; expected VLAN/direction |
| UAT-03 | Positive/negative detection | Approved benign traffic triggers expected rule only; timestamp + SID |
| UAT-04 | Traffic baseline/load | Peak PPS/throughput, drops, CPU, RAM, flow/emergency stats within approved limits |
| UAT-05 | SIEM ingestion | Correct sensor ID, event timestamp, source/destination; measured delay |
| UAT-06 | Restart/VM reboot | Sensor restores; logs retained; measured detection gap |
| UAT-07 | Log rotation/disk alerts | New log written, shipper catches up, retention enforced |
| UAT-08 | Rollback | Previous digest/config/rules restored; capture and ingestion recover |
| UAT-09 | Application regression | Passive mirror deployment does not disrupt service |
| UAT-10 | Release identity | Image digest, approved rules hash, config diff and approvals recorded |

Threshold တွေကို network owner / security owner နဲ့ ကြိုတင် သတ်မှတ်ပါ။ ဥပမာ packet drop delta, event delay, disk usage, false-positive rate ကို တိုင်းပါ။ ဒီ matrix က test plan ဖြစ်ပြီး PASS result မဟုတ်ပါ။

## 6. Production — change-controlled deployment

UAT အောင်ထားတဲ့ image digest, ruleset artifact နှင့် config baseline ကိုသာ သုံးပါ။ Production-specific HOME_NET/NIC/sensor metadata ကွာခြားရင် config diff ကို review လုပ်ပြီး validation ပြန်လုပ်ပါ။ အောက်က deployment commands က Linux VM အတွက်သာ ဖြစ်ပါတယ်။

~~~bash
cd suricata/02-installation/docker/production
umask 027
mkdir -p config rules logs evidence backup
cp -n .env.example .env
chmod 600 .env
nano .env
~~~

Approved release store မှ config folder နှင့် rules/suricata.rules ကို ဒီ directory ထဲ copy လုပ်ပါ။ Approved SHA256 manifest ကို evidence/approved-rules.sha256 အနေနဲ့ ထည့်ပါ (entry path rules/suricata.rules)။ Previous live config ကို မဖျက်ခင် backup ယူပါ။ First deployment ဆိုရင် prior release မရှိကြောင်း record ထားပါ။

~~~bash
set -a
. ./.env
set +a
printf '%s\n' "$SURICATA_IMAGE" | grep -Eq '@sha256:[0-9a-f]{64}$' || { echo 'Approved digest required'; exit 1; }
ip link show "$CAPTURE_IFACE"
sha256sum -c evidence/approved-rules.sha256
docker pull "$SURICATA_IMAGE"
docker compose config --quiet
docker compose run --rm --no-deps sensor -T -c /etc/suricata/suricata.yaml --init-errors-fatal -S /rules/suricata.rules -l /var/log/suricata
~~~

Command တစ်ခုခု fail ဖြစ်ရင် ဆက်မလုပ်ပါနဲ့။ UAT evidence၊ change ticket၊ maintenance window၊ log shipper/monitoring ready ဖြစ်မှ deploy ပါ။

~~~bash
docker compose up -d --force-recreate sensor
docker compose ps
docker compose logs --tail=100 sensor
docker compose exec sensor suricatasc -c uptime /run/suricata/suricata-command.socket
docker compose exec sensor suricatasc -c "iface-stat $CAPTURE_IFACE" /run/suricata/suricata-command.socket
sudo tail -n 2000 logs/eve.json | jq -c 'select(.event_type=="stats") | .stats.capture'
df -h logs
~~~

Production မှာ အရင်ဆုံး mirror visibility၊ normal application traffic နဲ့ SIEM event receipt စစ်ပါ။ Approved benign detection test ရှိမှ change window အတွင်း စမ်းပါ။ Real service traffic ကို attack လုပ်ပြီး စမ်းတာ မလုပ်ပါနဲ့။ Passive IDS sensor ရပ်သွားရင် traffic ကို inline မပိတ်ပေမယ့် monitoring gap ဖြစ်ပါတယ်။ Redundant sensor လိုရင် mirror duplication, event deduplication, independent host/power/failure domain ကို သီးခြား design လုပ်ပါ။

## 7. Logs, monitoring & retention

Docker json-file rotation က container stdout/stderr အတွက်သာ ဖြစ်ပါတယ်။ eve.json, fast.log, stats.log တို့ကို သီးသန့် rotate/ship လုပ်ရပါမယ်။ Linux host logrotate နမူနာ (actual absolute path အစားထိုးပါ) ကို UAT မှာ အရင်စမ်းပါ။

~~~text
/opt/suricata/production/logs/*.log /opt/suricata/production/logs/eve.json {
    daily
    maxsize 500M
    rotate 14
    missingok
    notifempty
    compress
    delaycompress
    sharedscripts
    postrotate
        /usr/bin/docker compose --project-directory /opt/suricata/production -f /opt/suricata/production/docker-compose.yml kill -s SIGHUP sensor
    endscript
}
~~~

logrotate invocation frequency က maxsize စစ်တဲ့ frequency ကို သတ်မှတ်ပါတယ်။ Local retention 14 rotations က နမူနာသာ ဖြစ်ပါတယ်။ EVE log file reopen ဖြစ်ကြောင်း၊ SIEM shipper က rotated files ကို duplicate/loss မရှိဘဲ ဖတ်ကြောင်း UAT test လုပ်ပါ။ SIGHUP failure ကို monitor လုပ်ပါ။ Logrotate config ကို privileged operator ထိန်းပါ။ Log directory permissions နှင့် logrotate su/create settings ကို actual ownership နဲ့ညှိပါ။

Disk sizing: measured average GB/day × retention days + peak/headroom + rotation buffer။ ဥပမာ 20 GB/day × 14 days = 280 GB (headroom မပါ)။ EVE logs မှာ sensitive IP/URL/DNS metadata ပါနိုင်လို့ restricted access, encrypted transport/storage, retention and deletion policy လိုပါတယ်။ Docker healthcheck ကို network health နဲ့ မရောပါနဲ့။

~~~bash
docker compose ps
docker stats --no-stream
sudo tail -n 2000 logs/eve.json | jq -c 'select(.event_type=="stats") | .stats.capture'
sudo tail -n 2000 logs/eve.json | jq -c 'select(.event_type=="alert") | {timestamp,src_ip,dest_ip,alert}'
df -h logs
~~~

Capture counters ကို interval နှစ်ခုကြား delta တွက်ပါ။ Counter reset ဖြစ်ရင် baseline ပြန်စပါ။ Last event time, kernel drops, flow emergency mode, disk space, process health, SIEM delay ကို alerting ချိတ်ပါ။ Dashboard integration အတွက် Phase 07 ကို ကြည့်ပါ။

## 8. Release backup, update & rollback

Update မတိုင်ခင် အောက်က command ကို **လက်ရှိ live release directory ထဲမှာ** run ပါ။ Candidate config/rules ကို live directory ထဲ အရင်မကူးပါနဲ့။

~~~bash
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
mkdir -p "backup/$STAMP"
cp -a .env docker-compose.yml config rules "backup/$STAMP/"
docker compose images > "backup/$STAMP/images.txt"
sha256sum rules/suricata.rules > "backup/$STAMP/rules.sha256"
~~~

Backup ကို restricted storage မှာ သိမ်းပြီး prior image digest ကို registry မှာ retain လုပ်ပါ။ New release ကို separate directory မှာ test လုပ်ပါ။ Same monitor NIC ပေါ် live sensors နှစ်ခု တပြိုင်နက် မစမ်းပါနဲ့။ Change window မှာ approved files ကို live directory ဆီ promote လုပ်ပြီး config test, recreate, capture check, SIEM check လုပ်ပါ။ Rule update job ကို Production runtime ထဲမှာ auto-run မလုပ်ပါနဲ့။

Rollback trigger: config test fail, sensor unhealthy, packet drops approved threshold ကျော်, SIEM ingestion မရ, false positives များလာခြင်း။ Prior release ID ကို သတ်မှတ်ပြီး backup ရှိကြောင်း စစ်ပါ။ အောက်က command က restore နမူနာပါ။

~~~bash
PREVIOUS=REPLACE_WITH_BACKUP_TIMESTAMP
test -f "backup/$PREVIOUS/.env" &&
test -s "backup/$PREVIOUS/rules/suricata.rules" || exit 1
docker compose stop sensor
FAILED="backup/failed-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$FAILED"
mv .env docker-compose.yml config rules "$FAILED/"
cp -a "backup/$PREVIOUS/.env" "backup/$PREVIOUS/docker-compose.yml" "backup/$PREVIOUS/config" "backup/$PREVIOUS/rules" ./
unset SURICATA_IMAGE CAPTURE_IFACE
docker compose config --quiet
docker compose run --rm --no-deps sensor -T -c /etc/suricata/suricata.yaml --init-errors-fatal -S /rules/suricata.rules -l /var/log/suricata
docker compose up -d --force-recreate sensor
docker compose ps
~~~

Config test fail ဖြစ်ရင် up မလုပ်ပါနဲ့။ Rollback command တစ်ခုချင်းစီ အောင်မှ နောက်တစ်ခုဆက်ပါ။ Restore ပြီး shell မှာ အရင် export လုပ်ထားတဲ့ SURICATA_IMAGE/CAPTURE_IFACE ကို unset လုပ်ပြီး .env အသစ်က တန်ဖိုးကို Compose သုံးနေကြောင်း စစ်ပါ။ Capture, alerts နှင့် SIEM recovery အောင်မှ rollback complete လို့ record လုပ်ပါ။ Logs ကို မဖျက်ပါနဲ့။ Stop/recreate အတွင်း detection gap ကို change ticket မှာ မှတ်ပါ။

## 9. Production handover

- [ ] Approved topology, SPAN/TAP mapping, VM sizing, management access
- [ ] Image digest, SBOM, security scan, package versions, release ID
- [ ] Ruleset/config checksum, UAT results, rollback record
- [ ] SIEM collector, dashboard, log retention and disk alerts
- [ ] Health/drops/latency alert thresholds and on-call owner
- [ ] Change approval, maintenance window, escalation and recovery procedure

ဒီ repo ထဲမှာ Compose deployment template နဲ့ runbook ကို ထည့်ထားပါတယ်။ Actual Windows/Linux host မှာ image build, config test, packet capture, load, rotation, restart နဲ့ rollback ကို မစမ်းရသေးပါ။ Docker Compose ဖိုင်ရှိရုံနဲ့ production-ready လို့ မယူဆပါနဲ့။ အထက်က acceptance gates အောင်ပြီးမှ Production အသုံးပြုပါ။

References: [Docker host networking](https://docs.docker.com/engine/network/drivers/host/) · [Compose services](https://docs.docker.com/reference/compose-file/services/) · [Suricata CLI](https://docs.suricata.io/en/suricata-7.0.14/manpages/suricata.html) · [Unix socket](https://docs.suricata.io/en/suricata-7.0.12/unix-socket.html) · [Log rotation](https://docs.suricata.io/en/suricata-8.0.9/output/log-rotation.html)

# Phase 02 — Installation

← [Phase 01 — Fundamentals](../01-fundamentals/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 03 — Configuration](../03-configuration/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Prerequisites & Installation](#installation)
- [Package Notes](#package-notes)
- [Service Validation](#validation)
- [Docker Compose — Lab / UAT / Production](./docker/README.md)
- [Docker on Linux](#docker-linux)
- [Docker Desktop on Windows](#docker-desktop-windows)
- [Windows Native](#windows-native)
- [Platform Selection](#platform-selection)

<a name="installation"></a>

## Prerequisites & Installation

Ubuntu 24.04 LTS VM ကို သုံးပါ။ Lab အတွက် 2–4 vCPU၊ 4–8 GB RAM နဲ့ 40 GB disk ကို စတင်နမူနာအဖြစ် သတ်မှတ်နိုင်ပါတယ်။ Production sizing မဟုတ်ပါ။

```bash
cat /etc/os-release
ip -br link
sudo apt update
sudo apt install -y suricata jq tcpdump
suricata -V
suricata --build-info
sudo systemctl stop suricata
sudo cp -a /etc/suricata/suricata.yaml /etc/suricata/suricata.yaml.bak
sudo suricata-update
```

<a name="package-notes"></a>

## Package Notes

Package repository မှာ suricata-update သီးသန့်ရှိလျှင် apt install suricata-update လုပ်ပါ။ Official stable PPA ကို အသုံးပြုမယ်ဆိုရင် Ubuntu release support ကို စစ်ပြီးမှ repository ထည့်ပါ။ အရင်ဆုံး Phase 03 မှာ interface နဲ့ HOME_NET သတ်မှတ်ပါ။

<a name="validation"></a>

## Service Validation

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl enable --now suricata
sudo systemctl status suricata --no-pager
sudo journalctl -u suricata -n 50 --no-pager
```


> **Enterprise Docker Compose:** Lab (Windows Docker Desktop / Linux), UAT နဲ့ Production (dedicated Linux VM) အတွက် [သီးသန့် deployment runbook နှင့် docker-compose.yml ဖိုင်များ](./docker/README.md) ကို အသုံးပြုပါ။ အောက်က နမူနာတွေက အခြေခံ installation အတွက် ဖြစ်ပါတယ်။

<a name="docker-linux"></a>

## Docker on Linux — IDS Lab

Ubuntu 24.04 LTS VM ပေါ် Docker Engine တင်ထားပြီးမှ စပါ။ [Docker guide](../../docker/README.md) ကို အသုံးပြုနိုင်ပါတယ်။ ဒီနည်းမှာ Ubuntu package မှ ကိုယ်တိုင် image build လုပ်မှာဖြစ်ပြီး မသိရတဲ့ third-party image မသုံးပါဘူး။ Native Suricata နဲ့ container ကို NIC တစ်ခုတည်းမှာ တပြိုင်နက် မစမ်းပါနဲ့။

### Step 1 — Project directory နဲ့ image

```bash
mkdir -p ~/suricata-docker/{config,state,logs}
cd ~/suricata-docker
cat > Dockerfile <<'EOF'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends suricata suricata-update ca-certificates && rm -rf /var/lib/apt/lists/*
ENTRYPOINT ["suricata"]
EOF
docker build -t suricata-lab:ubuntu24 .
docker run --rm suricata-lab:ubuntu24 -V
```

FROM က base OS ကို သတ်မှတ်တယ်။ RUN က package တင်ပြီး APT cache ဖယ်တယ်။ ENTRYPOINT ကြောင့် container ကို start လုပ်ချိန်မှာ Suricata process တက်မယ်။ Production မှာ base digest နှင့် package version ကို pin လုပ်ပြီး image scan လုပ်ပါ။

### Step 2 — Default configuration နှင့် rules

```bash
docker create --name suricata-init suricata-lab:ubuntu24
docker cp suricata-init:/etc/suricata/. ./config/
docker rm suricata-init
docker run --rm --entrypoint suricata-update \
  -v "$PWD/config:/etc/suricata" \
  -v "$PWD/state:/var/lib/suricata" \
  suricata-lab:ubuntu24
ip -br link
sudoedit config/suricata.yaml
```

docker cp က image ထဲက default config ကို host ဆီ ထုတ်ပေးပါတယ်။ state directory မှာ update လုပ်ထားတဲ့ rules တွေကို သိမ်းမယ်။ Phase 03 အတိုင်း HOME_NET၊ AF_PACKET interface နဲ့ EVE output ကို ပြင်ပါ။ ဥပမာ ens192 ကို host VM ရဲ့ monitoring NIC အတိုင်း ပြောင်းပါ။ rule-files နှင့် default-rule-path ကို state directory အောက်က rules နဲ့ ကိုက်ညီကြောင်း စစ်ပါ။

### Step 3 — Compose configuration

compose.yaml ဆောက်ပါ။

```yaml
services:
  suricata:
    image: suricata-lab:ubuntu24
    network_mode: host
    cap_drop: [ALL]
    cap_add: [NET_ADMIN, NET_RAW, SYS_NICE]
    command: ["-c", "/etc/suricata/suricata.yaml", "--af-packet=ens192"]
    volumes:
      - ./config:/etc/suricata:ro
      - ./state:/var/lib/suricata:ro
      - ./logs:/var/log/suricata
    restart: unless-stopped
```

network_mode: host က Linux host network namespace ကို သုံးတာပါ။ NET_RAW က packet capture၊ NET_ADMIN က interface ဆိုင်ရာ operation၊ SYS_NICE က scheduling အတွက် ဖြစ်ပါတယ်။ Config နဲ့ rules ကို read-only mount လုပ်ပြီး logs ကိုတော့ write လုပ်နိုင်အောင်ထားပါတယ်။ ဒီ lab image က root UID နဲ့ run တာဖြစ်လို့ production မှာ package-specific non-root permissions ကို သီးခြား validate လုပ်ပါ။ privileged: true မလိုအပ်ဘဲ မသုံးပါနဲ့။

```bash
docker compose config
docker compose run --rm --no-deps suricata -T -c /etc/suricata/suricata.yaml
docker compose up -d
docker compose ps
docker compose logs --tail=50
sudo tail -n 5 logs/eve.json
```

Config test အောင်မှ up လုပ်ပါ။ Phase 05 မှာ ICMP lab alert စမ်းပြီး Phase 07 dashboard ကို logs/eve.json နဲ့ ချိတ်ပါ။ Rule update လုပ်ချင်ရင် Step 2 command ကို ပြန် run ပြီး config test နှင့် controlled restart လုပ်ပါ။ ရပ်ချင်ရင် docker compose down လုပ်ပါ။ logs၊ state နဲ့ config directory တွေ မဖျက်ပါနဲ့။

Docker Desktop on Windows/WSL2 ရဲ့ host networking က native Linux AF_PACKET နဲ့ တူတာမဟုတ်ပါ။ Windows physical NIC ရဲ့ mirrored traffic အားလုံးကို container မြင်မယ်လို့ မယူဆပါနဲ့။ VM lab အတွက် Linux VM ပေါ် Docker Engine သုံးတာ ပိုရှင်းပါတယ်။

<a name="docker-desktop-windows"></a>

## Docker Desktop on Windows — IDS Lab

Windows 10/11 laptop သို့မဟုတ် PC မှာ Docker Desktop (WSL 2 backend, Linux containers) သုံးပြီး Suricata စမ်းချင်ရင် ဒီနည်းကို သုံးပါ။ Windows မှာ Suricata installer နဲ့ Npcap တင်စရာမလိုဘဲ container ထဲမှာ Suricata run ပါမယ်။ Windows NIC က packet ကို capture လုပ်ပြီး PCAP ထုတ်ချင်ရင်တော့ Windows ဘက်မှာ Wireshark/Npcap လိုပါမယ်။

ဒီ lab မှာ အပိုင်းနှစ်ပိုင်း ပါပါတယ်။

- **Live IDS Lab** — Suricata container ရဲ့ eth0 ကနေ ဝင်/ထွက်တဲ့ packet တွေကို စစ်ပြီး alert ထုတ်မယ်။
- **PCAP Analysis** — Windows မှာ capture လုပ်ထားတဲ့ PCAP file ကို container ထဲက Suricata နဲ့ ပြန်စစ်မယ်။

```text
Windows 10/11
  |
  +-- Docker Desktop (WSL 2 / Linux containers)
  |     |
  |     +-- Compose bridge network
  |           |
  |           +-- suricata (eth0) <-- ICMP --> target
  |                 |
  |                 +-- eve.json / fast.log
  |
  +-- C:\SuricataLab\docker-desktop\logs
  +-- Wireshark / Npcap (optional) --> pcap --> Suricata
```

Docker Desktop မှာ Linux container က Windows physical Ethernet/Wi-Fi NIC ကို တိုက်ရိုက် access မရပါဘူး။ Docker Desktop ရဲ့ host networking feature ကို enable လုပ်ရင်လည်း Layer 4 (TCP/UDP) အတွက်သာ ဖြစ်တာကြောင့် Linux host ပေါ်က AF_PACKET sensor နဲ့ မတူပါဘူး။ ဒီ lab အတွက် host networking၊ port publishing နဲ့ privileged mode မလိုပါဘူး။ Compose bridge network ထဲမှာတောင် container အားလုံးရဲ့ unicast traffic ကို အလိုအလျောက် မြင်ရတာ မဟုတ်ပါဘူး။

### Step 1 — Docker Desktop စစ်ဆေးခြင်း

Docker Desktop မတင်ရသေးရင် [Windows installation](https://docs.docker.com/desktop/setup/install/windows-install/) အတိုင်း တင်ပါ။ Docker Desktop ကို start လုပ်ပြီး Settings → General → Use the WSL 2 based engine ကို စစ်ပါ။ Linux containers mode ဖြစ်ရပါမယ်။

Windows PowerShell မှာ အောက်က command တွေ run ပါ။

```powershell
wsl --status
wsl --list --verbose
docker version
docker compose version
docker info --format '{{.OSType}}'
```

နောက်ဆုံး command ရဲ့ output က `linux` ဖြစ်ရပါမယ်။ `windows` ဖြစ်နေရင် Docker Desktop menu ကနေ Linux containers ကို ပြောင်းပါ။ Docker Engine မတက်သေးရင် ကျန်တဲ့ step တွေ မလုပ်ခင် Docker Desktop တက်အောင် အရင်လုပ်ပါ။

### Step 2 — Project directory နဲ့ Dockerfile

PowerShell မှာ:

```powershell
New-Item -ItemType Directory -Force C:\SuricataLab\docker-desktop | Out-Null
Set-Location C:\SuricataLab\docker-desktop
New-Item -ItemType Directory -Force config,state,logs,pcap | Out-Null

@'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends suricata suricata-update ca-certificates iproute2 iputils-ping && rm -rf /var/lib/apt/lists/*
ENTRYPOINT ["suricata"]
'@ | Set-Content -Encoding ascii Dockerfile

docker build -t suricata-desktop:ubuntu24 .
docker run --rm suricata-desktop:ubuntu24 -V
docker run --rm suricata-desktop:ubuntu24 --build-info
```

Ubuntu 24.04 package repository က Suricata ကို သုံးထားပါတယ်။ Latest upstream version လို့ မယူဆပါနဲ့။ `-V` နဲ့ installed version ကို စစ်ပါ။ `iproute2` က interface စစ်ဖို့၊ `iputils-ping` က lab traffic ထုတ်ဖို့ ထည့်ထားတာပါ။

### Step 3 — Configuration နဲ့ Local Rule

Image ထဲမှာ ပါလာတဲ့ default configuration ကို Windows folder ထဲ အရင်ထုတ်ပါ။ ဒီ command တွေက ပထမဆုံး setup အတွက်ပါ။ ပြင်ပြီးသား configuration ကို overwrite မလုပ်ပါနဲ့။

```powershell
docker create --name suricata-desktop-init suricata-desktop:ubuntu24
docker cp suricata-desktop-init:/etc/suricata/. ./config/
docker rm suricata-desktop-init
Test-Path .\config\suricata.yaml

@'
alert icmp any any -> any any (msg:"LAB ICMP Echo Request"; itype:8; sid:1000001; rev:1;)
'@ | Set-Content -Encoding ascii .\config\local.rules

notepad .\config\suricata.yaml
```

`suricata.yaml` ထဲက ရှိပြီးသား setting တွေကို စစ်ပါ။ YAML key အသစ်တွေ ထပ်ပွားမရေးပါနဲ့။

- `outputs` ထဲမှာ `eve-log` နဲ့ `fast` ကို enabled ဖြစ်အောင်ထားပါ။ `eve-log` ရဲ့ types ထဲမှာ `alert` ပါရပါမယ်။
- `default-log-dir` က `/var/log/suricata` ဖြစ်ရပါမယ်။
- AF_PACKET interface ကို command မှာ `eth0` လို့ ပေးထားတာကြောင့် Windows adapter name မထည့်ပါနဲ့။
- ဒီ lab rule မှာ source/destination ကို `any` သုံးထားလို့ HOME_NET subnet ပေါ် မမှီပါဘူး။ Actual network အတွက် rule ရေးမယ်ဆိုရင် Phase 03 အတိုင်း HOME_NET ကို သတ်မှတ်ပါ။

`itype:8` က IPv4 ICMP Echo Request ကို စစ်တာပါ။ `sid:1000001` က ကိုယ်ပိုင် lab rule ရဲ့ ID ဖြစ်ပါတယ်။ အစပိုင်းမှာ `-S` နဲ့ ဒီ rule တစ်ခုတည်းကို load လုပ်မှာမို့ အင်တာနက်က rule set download လုပ်စရာ မလိုပါဘူး။

### Step 4 — Docker Compose

အောက်က command နဲ့ `compose.yaml` ဆောက်ပါ။

```powershell
@'
services:
  suricata:
    image: suricata-desktop:ubuntu24
    cap_add:
      - NET_ADMIN
      - NET_RAW
      - SYS_NICE
    command:
      - -c
      - /etc/suricata/suricata.yaml
      - --af-packet=eth0
      - -S
      - /etc/suricata/local.rules
      - -l
      - /var/log/suricata
    volumes:
      - ./config:/etc/suricata:ro
      - ./state:/var/lib/suricata:ro
      - ./logs:/var/log/suricata
      - ./pcap:/pcap:ro
  target:
    image: busybox:1.37
    command: ["sleep", "infinity"]
'@ | Set-Content -Encoding ascii compose.yaml

docker compose config
docker compose run --rm --no-deps suricata -T -c /etc/suricata/suricata.yaml -S /etc/suricata/local.rules
```

Compose က default bridge network ဆောက်ပေးပါတယ်။ `target` က ping စမ်းဖို့ သီးသန့် container ပါ။ NET_RAW၊ NET_ADMIN နဲ့ SYS_NICE က capture နဲ့ scheduling အတွက် ပေးထားတဲ့ Linux capabilities ဖြစ်ပါတယ်။ Config၊ rule state နဲ့ PCAP folder ကို read-only mount လုပ်ထားပြီး logs folder ကိုတော့ write လုပ်နိုင်အောင်ထားပါတယ်။ Lab မှာ root process သုံးထားပါတယ်။

Config test အောင်မှ ဆက်ပါ။

### Step 5 — Start and verify

```powershell
docker compose up -d
docker compose ps
docker compose logs --tail=50 suricata
docker compose exec suricata ip -br address
```

Suricata နဲ့ target နှစ်ခုလုံး Up ဖြစ်ရပါမယ်။ Suricata logs မှာ packet capture threads စတင်ကြောင်း စစ်ပါ။ `eth0` မဟုတ်ရင် command ထဲက interface ကို actual container interface အတိုင်း ပြောင်းပြီး config test / restart ပြန်လုပ်ပါ။

Docker Desktop → Containers မှာ project ကို ဖွင့်ကြည့်ရင် suricata နဲ့ target ကို တွေ့ရပါမယ်။ Container log ကို Docker Desktop ကနေ ကြည့်လို့ရပေမယ့် Suricata ရဲ့ security event တွေကို Windows logs folder ထဲက EVE JSON မှာ စစ်ရပါမယ်။

### Step 6 — Live IDS alert စမ်းခြင်း

Suricata capture စတင်ပြီးမှ Suricata container ရဲ့ network namespace ထဲကနေ target ကို ping လုပ်ပါ။

```powershell
docker compose exec suricata ping -4 -c 4 target
Get-Content .\logs\fast.log -Tail 10
Get-Content .\logs\eve.json -Tail 10
```

EVE JSON ထဲက alert event သီးသန့် ကြည့်ချင်ရင်:

```powershell
Get-Content .\logs\eve.json |
  ForEach-Object { $_ | ConvertFrom-Json } |
  Where-Object { $_.event_type -eq 'alert' } |
  Select-Object timestamp,src_ip,dest_ip,@{Name='signature';Expression={$_.alert.signature}},@{Name='sid';Expression={$_.alert.signature_id}} |
  Format-Table -AutoSize
```

မျှော်မှန်းရမယ့် output နမူနာ (actual IP နဲ့ timestamp က ကွာပါမယ်):

```text
src_ip       dest_ip      signature              sid
------       -------      ---------              ---
172.20.0.2   172.20.0.3   LAB ICMP Echo Request   1000001
```

Ping အောင်ပြီး SID 1000001 alert ထွက်ရင် live IDS lab အောင်ပါတယ်။ Ping အောင်ရုံနဲ့ Suricata detection အောင်ပြီလို့ မယူဆပါနဲ့။ Windows physical NIC ကို စောင့်ကြည့်နေတာလည်း မဟုတ်ပါဘူး။

### Step 7 — Windows PCAP file ကို offline စစ်ခြင်း

Windows Ethernet/Wi-Fi traffic ကို စစ်ချင်ရင် ကိုယ်ပိုင် သို့မဟုတ် capture လုပ်ခွင့်ရှိတဲ့ network မှာ Wireshark/Npcap နဲ့ capture လုပ်ပါ။ ဥပမာ ကိုယ်ပိုင် lab gateway ကို `ping -4` နဲ့ စမ်းပြီး capture ကို libpcap format နဲ့ `C:\SuricataLab\docker-desktop\pcap\sample.pcap` မှာ သိမ်းပါ။ PCAP မှာ sensitive traffic ပါနိုင်တာကြောင့် public repo ထဲ မတင်ပါနဲ့။

```powershell
Test-Path .\pcap\sample.pcap
New-Item -ItemType Directory -Force .\logs\offline | Out-Null

docker run --rm --network none --mount "type=bind,source=$($PWD.Path)\config,target=/etc/suricata,readonly" --mount "type=bind,source=$($PWD.Path)\pcap,target=/pcap,readonly" --mount "type=bind,source=$($PWD.Path)\logs\offline,target=/output" suricata-desktop:ubuntu24 -c /etc/suricata/suricata.yaml -S /etc/suricata/local.rules -r /pcap/sample.pcap -l /output

Get-Content .\logs\offline\eve.json -Tail 10
```

`-r` က capture file ဖတ်တာပါ။ Live capture မဟုတ်လို့ Windows NIC access၊ host network နဲ့ NET_ADMIN capability မလိုပါဘူး။ PCAP ထဲမှာ ICMP Echo Request ပါမှ ဒီ local rule နဲ့ alert ထွက်ပါမယ်။ Live logs နဲ့ offline logs ကို မရောအောင် ခွဲထားပါတယ်။ Offline analysis ပြီးသွားရင် container က exit ဖြစ်တာ ပုံမှန်ပါ။

### Step 8 — Rule set ထပ်ထည့်ချင်ရင် (Optional)

Local rule တစ်ခုတည်းနဲ့ စမ်းပြီးမှ ET Open rules ထည့်ပါ။ Internet access လိုပါတယ်။

```powershell
docker run --rm --entrypoint suricata-update --mount "type=bind,source=$($PWD.Path)\config,target=/etc/suricata" --mount "type=bind,source=$($PWD.Path)\state,target=/var/lib/suricata" suricata-desktop:ubuntu24

Get-ChildItem .\state\rules
```

`config/suricata.yaml` ထဲက ရှိပြီးသား `default-rule-path` ကို `/var/lib/suricata/rules` ဖြစ်အောင် စစ်ပြီး `rule-files` ထဲမှာ `suricata.rules` ထည့်ထားပါ။ Compose command ထဲက `-S` ကို `-s` ပြောင်းပါ။ `-S` က local rule တစ်ခုတည်း load လုပ်ပြီး `-s` က YAML ထဲက rule set နဲ့ local rule ကို တွဲ load လုပ်တာပါ။ SID ထပ်နေတာ မရှိကြောင်းလည်း စစ်ပါ။

```powershell
docker compose run --rm --no-deps suricata -T -c /etc/suricata/suricata.yaml -s /etc/suricata/local.rules
docker compose up -d --force-recreate suricata
docker compose logs --tail=50 suricata
```

Config test မအောင်ရင် recreate မလုပ်ပါနဲ့။ Rule update တိုင်းမှာလည်း test ပြီးမှ restart လုပ်ပါ။

### Step 9 — Troubleshooting နဲ့ Stop

| ပြဿနာ | စစ်ရန် |
|---|---|
| Docker daemon ကို connect မရ | Docker Desktop တက်နေသလား၊ `docker version` မှာ Server ပါသလား |
| Image build မရ | Internet၊ proxy/DNS၊ Ubuntu package repository စစ်ပါ |
| Interface not found | `docker compose exec suricata ip -br address` သို့မဟုတ် container မတက်လျှင် `docker compose run --rm --no-deps --entrypoint ip suricata -br address` |
| Permission denied / AF_PACKET error | Linux containers mode၊ capabilities၊ Docker Desktop security policy စစ်ပါ။ privileged mode ကို အလွယ်တကူ မဖွင့်ပါနဲ့ |
| Ping အောင်ပြီး alert မထွက် | Capture threads တက်ပြီးမှ ping လုပ်ထားသလား၊ IPv4 သုံးထားသလား၊ local rule path၊ SID နဲ့ EVE alert output စစ်ပါ |
| Checksum error | Lab traffic offloading ကြောင့် ဖြစ်နိုင်ပါတယ်။ အကြောင်းရင်းကို logs/stats မှာ စစ်ပါ။ လိုမှ lab အတွက်သာ `-k none` ထည့်စမ်းပြီး production မှာ မူလ validation ကို ပြန်ထားပါ |
| Windows မှာ log file မတွေ့ | Project directory၊ bind mounts၊ Docker Desktop file sharing နဲ့ output path စစ်ပါ |
| Windows Wi-Fi traffic မမြင် | Container eth0 နဲ့ Windows physical NIC က မတူပါ။ Step 7 PCAP နည်းကို သုံးပါ |

```powershell
docker compose down
Get-ChildItem .\logs
```

Container တွေကို ဖယ်လိုက်ရင်လည်း bind mount လုပ်ထားတဲ့ config၊ logs၊ state နဲ့ pcap directory တွေ Windows မှာ ကျန်ပါမယ်။ ပြန်စချင်ရင် `docker compose up -d` သုံးပါ။

ဒီ lab က dashboard မပါသေးပါဘူး။ Phase 07 မှာ EVE JSON ကို dashboard နဲ့ ချိတ်နိုင်ပါတယ်။ Windows network ကို live IDS sensor အနေနဲ့ တကယ်သုံးချင်ရင် အောက်က Windows Native/Npcap နည်း၊ သို့မဟုတ် monitoring NIC / SPAN traffic ရရှိတဲ့ dedicated Linux VM နည်းကို ရွေးပါ။

ကိုးကားရန်: [Docker Desktop WSL 2 backend](https://docs.docker.com/desktop/features/wsl/) · [Docker host networking limitations](https://docs.docker.com/engine/network/drivers/host/) · [Compose networking](https://docs.docker.com/compose/how-tos/networking/) · [Suricata command line options](https://docs.suricata.io/en/suricata-7.0.15/command-line-options.html)

ဒီ Windows Docker Desktop လမ်းညွှန်ကို documentation အရ ပြင်ဆင်ထားတာဖြစ်ပြီး actual Windows laptop မှာ build/capture test မလုပ်ရသေးပါ။


<a name="windows-native"></a>

## Windows Native — IDS Lab

### Step 1 — Installation

Windows x64 VM မှာ [Suricata official download](https://suricata.io/download/) က Windows installer ကို ရယူပါ။ Live packet capture အတွက် [Npcap](https://npcap.com/) တင်ရပါမယ်။ Npcap license နဲ့ organization usage conditions ကို စစ်ပါ။ Installer signature နဲ့ release version ကို မှတ်တမ်းတင်ပါ။ Installation directory ကို installer မှာ စစ်ပါ။

### Step 2 — PowerShell စစ်ဆေးခြင်း

Administrator PowerShell မှာ:

```powershell
Get-NetAdapter
Get-NetIPAddress -AddressFamily IPv4
Set-Location 'C:\Program Files\Suricata'
.\suricata.exe -V
.\suricata.exe --build-info
.\suricata.exe --help
```

Get-NetAdapter က NIC name/status၊ Get-NetIPAddress က IPv4 address ပြပေးပါတယ်။ Install path ကွာလျှင် ပြောင်းပါ။ Suricata version၊ capture support နဲ့ CLI options ကို မှတ်ထားပါ။

### Step 3 — Config နှင့် rule

```powershell
Copy-Item .\suricata.yaml .\suricata.yaml.bak
New-Item -ItemType Directory -Force C:\SuricataLab\logs,C:\SuricataLab\rules
notepad .\suricata.yaml
notepad C:\SuricataLab\rules\local.rules
```

YAML ရှိ HOME_NET ကို lab subnet အတိုင်းပြောင်းပါ။ rule-files စာရင်းတွင် C:/SuricataLab/rules/local.rules ကို absolute path ဖြင့် ထည့်ပါ။ ရှိပြီးသား rule file entries မရနိုင်လျှင် lab config copy မှာ ပြင်ပါ။ EVE output enabled ဖြစ်ကြောင်း စစ်ပါ။ local.rules ထဲ Phase 04 ရဲ့ ICMP alert rule ထည့်ပါ။

```powershell
.\suricata.exe -T -c .\suricata.yaml
.\suricata.exe -c .\suricata.yaml -i 192.168.50.30 -l C:\SuricataLab\logs
```

-i မှာ live capture လုပ်မယ့် NIC ၏ IPv4 address နမူနာကို သုံးထားပါတယ်။ Installed version ရဲ့ help နှင့် interface selection ကို စစ်ပြီး actual NIC ကို သတ်မှတ်ပါ။ Lab packet capture ကို စမ်းပြီးမှ deployment ဆက်ပါ။

နောက် PowerShell window မှာ:

```powershell
Get-Content C:\SuricataLab\logs\eve.json -Tail 5 -Wait
```

Client VM ကနေ monitored Windows VM ကို ping လုပ်ပြီး alert ရှိမရှိ စစ်ပါ။ Ctrl+C နဲ့ foreground capture ရပ်နိုင်ပါတယ်။ Npcap access၊ Windows Firewall ရဲ့ ICMP policy နဲ့ HOME_NET ကို troubleshooting လုပ်ပါ။ Firewall ကို အကုန်မပိတ်ပါနဲ့။

Windows IPS ကို WinDivert အခြေခံ Layer 4 inline mode နဲ့ support လုပ်တဲ့ version တွေ ရှိပါတယ်။ Linux AF_PACKET config ကို Windows မှာ တိုက်ရိုက်မသုံးရပါ။ ဒီ draft မှာ Windows ကို IDS lab အထိသာ စမ်းသပ်ဖို့ ရည်ရွယ်ထားပါတယ်။

<a name="platform-selection"></a>

## Platform Selection

| Platform | Lab | UAT / Production |
|---|---|---|
| Ubuntu native | IDS နှင့် IPS | Dedicated Linux VM၊ capture နှင့် capacity test လုပ်ပြီးမှ |
| Docker on Linux | IDS နှင့် dashboard stack | Container permissions၊ packet visibility၊ persistent storage စစ်ပြီးမှ |
| Windows native | IDS နှင့် PCAP analysis | Windows-specific support၊ driver license နှင့် deployment validation လို |
| Docker Desktop on Windows | Container-local live IDS / PCAP analysis / dashboard lab | Physical network sensor အဖြစ် မယူဆရ |

ကိုးကားရန်: [Suricata Windows installation](https://docs.suricata.io/en/suricata-8.0.9/install/windows.html) · [Suricata security and container capabilities](https://docs.suricata.io/en/suricata-7.0.13/security.html) · [Windows IPS](https://docs.suricata.io/en/suricata-8.0.1/ips/setting-up-ipsinline-for-windows.html)

ဒီ platform နမူနာတွေက draft ဖြစ်ပြီး actual OS/VM မှာ build၊ capture၊ service test မလုပ်ရသေးပါ။


---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 01 — Fundamentals](../01-fundamentals/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 03 — Configuration](../03-configuration/README.md) →

# Phase 02 — Installation

← [Phase 01 — Fundamentals](../01-fundamentals/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 03 — Configuration](../03-configuration/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Prerequisites & Installation](#installation)
- [Package Notes](#package-notes)
- [Service Validation](#validation)
- [Docker on Linux](#docker-linux)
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
| Docker Desktop | PCAP analysis / dashboard lab | Physical network sensor အဖြစ် မယူဆရ |

ကိုးကားရန်: [Suricata Windows installation](https://docs.suricata.io/en/suricata-8.0.9/install/windows.html) · [Suricata security and container capabilities](https://docs.suricata.io/en/suricata-7.0.13/security.html) · [Windows IPS](https://docs.suricata.io/en/suricata-8.0.1/ips/setting-up-ipsinline-for-windows.html)

ဒီ platform နမူနာတွေက draft ဖြစ်ပြီး actual OS/VM မှာ build၊ capture၊ service test မလုပ်ရသေးပါ။


---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 01 — Fundamentals](../01-fundamentals/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 03 — Configuration](../03-configuration/README.md) →

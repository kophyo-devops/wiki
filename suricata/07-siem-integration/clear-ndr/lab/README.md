# 01 — Lab / Docker Desktop & Linux

[Clear NDR မာတိကာ](../README.md) · [UAT](../uat/README.md)

## 1. Windows 10/11 laptop

Official deployment က Linux Docker အတွက် ဖြစ်ပါတယ်။ Windows native Docker containers မသုံးပါ။ WSL2 + Docker Desktop ကို UI / offline PCAP evaluation အတွက်သာ experimental လုပ်ပါ။ Windows NIC ကို Linux container က တိုက်ရိုက် sniff မလုပ်နိုင်ပါ။ Full stack ပိုတည်ငြိမ်ချင်ရင် Ubuntu VM နဲ့ အောက်က Linux နည်းကို သုံးပါ။

Administrator PowerShell:

~~~powershell
wsl --status
wsl --list --verbose
docker version
docker compose version
docker info --format '{{.OSType}}'
~~~

WSL မရှိသေးမှ wsl --install -d Ubuntu-24.04 လုပ်ပါ။ Reboot လိုရင် reboot လုပ်ပါ။ Docker Desktop → Settings → General → WSL 2 engine; Resources → WSL Integration → Ubuntu distro enable လုပ်ပါ။ Host RAM များလျှင် WSL memory 12–16 GB စီစဉ်ပါ။ Windows host ရဲ့ workload အတွက် RAM ကျန်ရပါမယ်။

Ubuntu WSL terminal:

~~~bash
uname -m
free -h
df -h
docker info --format '{{.OSType}}'
docker compose version
ip -br link
~~~

x86_64 / linux ဖြစ်ရပါမယ်။ Repo/config ကို /mnt/c ထက် WSL Linux filesystem မှာထားတာ ပိုသင့်တော်ပါတယ်။ Docker Desktop daemon က WSL user distro နဲ့ မတူတဲ့ network namespace ရှိနိုင်ပါတယ်။ Linux VM သုံးရင် host networking စမ်းလို့ ပိုရှင်းပါတယ်။

## 2. Install stamusctl (Linux / WSL)

~~~bash
sudo apt update
sudo apt install -y curl wget ca-certificates jq
mkdir -p "$HOME/downloads/clearndr"
cd "$HOME/downloads/clearndr"
wget -O stamusctl-linux-amd64 https://github.com/StamusNetworks/stamusctl/releases/latest/download/stamusctl-linux-amd64
sha256sum stamusctl-linux-amd64
sudo install -m 0755 stamusctl-linux-amd64 /usr/local/bin/stamusctl
stamusctl version
~~~

ဒီ latest download က Lab အတွက်သာ။ UAT/Production မှာ exact CLI release URL နှင့် trusted release checksum/signature စစ်ပြီးမှ install လုပ်ပါ။ Hash ကို ကိုယ်တိုင်တွက်တာက identity record သာဖြစ်ပြီး publisher verification မဟုတ်ပါ။

## 3. WSL2 PCAP evaluation

Isolated network / firewall မှာ စမ်းပါ။ WSL terminal ထဲက ip -br link နဲ့ interface ကို စစ်ပါ။ ဥပမာ eth0 (ကိုယ့် setup အတိုင်း ပြောင်းရန်)။ Docker Desktop host networking က physical packet capture မပံ့ပိုးတာကြောင့် sensor interface error ဖြစ်နိုင်ပါတယ်။ ဒီ command က experimental ဖြစ်ပြီး Windows support guarantee မဟုတ်ပါ။

~~~bash
mkdir -p "$HOME/clearndr-wsl"
cd "$HOME/clearndr-wsl"
stamusctl compose init --version 1.2.1 \
  suricata.interfaces=eth0 \
  opensearch.memory=2g \
  globals.restartmode=no \
  opensearch.openport=false \
  opensearch.dashboards.openport=false \
  rabbitmq.openport=false \
  arkime.openport=false \
  cron.updatesurirules.enabled=false \
  aichat=false
find config -maxdepth 2 -iname '*compose*y*ml'
~~~

Generated manifest ကို review လုပ်ပြီးမှ launch ပါ။ Open ports တွေကို Windows firewall / network firewall အပြင်ဘက်ကနေ စစ်ပါ။ Default login ရှိနေချိန် LAN/Public access မပေးပါနှင့်။

~~~bash
stamusctl compose up -d
stamusctl compose ps
stamusctl compose logs --tail 50
~~~

Windows browser မှ https://localhost/ ကိုဖွင့်ပါ။ Port conflict ဖြစ်ရင် stamusctl config keys နှင့် generated Compose port mapping ကို စစ်ပါ။ Windows Docker Desktop မကိုက်ညီရင် Linux VM lab ဆီပြောင်းပါ။ privileged mode တိုးပေးပြီး အတင်းပြင်တာ မလုပ်ပါနှင့်။

## 4. Ubuntu VM lab — recommended

Ubuntu 24.04 amd64 VM (4–8 vCPU / 12–16 GB RAM နမူနာ) မှာ [Docker Engine guide](../../../02-installation/README.md) အတိုင်း Docker Engine + Compose plugin setup လုပ်ပါ။ Official lab guide ရဲ့ dummy interface နည်းက PCAP analysis ကို normal network traffic နဲ့ မရောအောင် ကူညီပါတယ်။

~~~bash
sudo ip link add tppdummy0 type dummy
sudo ip link set dev tppdummy0 mtu 1572
sudo ip link set dev tppdummy0 up
ip -br link
mkdir -p "$HOME/clearndr-vm"
cd "$HOME/clearndr-vm"
stamusctl compose init --version 1.2.1 \
  suricata.interfaces=tppdummy0 \
  suricata.homenet=192.168.50.0/24 \
  opensearch.memory=2g \
  globals.restartmode=no \
  opensearch.openport=false \
  opensearch.dashboards.openport=false \
  rabbitmq.openport=false \
  arkime.openport=false \
  cron.updatesurirules.enabled=false \
  aichat=false
~~~

Dummy NIC က reboot နောက် ပြန်ဖန်တီးဖို့ လိုနိုင်ပါတယ်။ Live capture လိုရင် authorized VM monitor NIC သို့မဟုတ် lab network interface ကိုသုံးပါ။ UI အတွက် SSH local port forward နမူနာ (VM management IP ကို အစားထိုးရန်):

~~~powershell
ssh -L 8443:127.0.0.1:443 operator@192.168.50.10
~~~

VM firewall က UI access ကို management path အတွင်းသာ ကန့်သတ်ထားရပါမယ်။ Generated Compose review ပြီး:

~~~bash
stamusctl compose up -d
stamusctl compose ps
stamusctl compose logs --tail 50
~~~

Windows browser https://localhost:8443/ မှ ဝင်ပါ။ Certificate warning ဖြစ်ရင် lab certificate fingerprint/hostname ကို verify လုပ်ပါ။ Production မှာ self-signed warning bypass မလုပ်ပါနှင့်။

## 5. First login and PCAP

Initial default account: clearndr / clearndr (official default; ချက်ချင်းပြောင်းပါ)။ Top right username → Account Settings → Change password. Admin password ကို password manager မှာ သိမ်းပါ။

Wireshark မှာ ကိုယ်ပိုင် test network ကို capture လုပ်ပြီး sample.pcap ထုတ်ပါ။ Windows မှ WSL သို့ file ကူးနိုင်ပါတယ်။ PCAP ထဲ sensitive information ပါနိုင်ပါတယ်။

~~~bash
mkdir -p "$HOME/pcap"
# sample.pcap ကို ဒီ folder ထဲ copy လုပ်ပြီးမှ
test -s "$HOME/pcap/sample.pcap"
stamusctl compose readpcap "$HOME/pcap/sample.pcap"
~~~

Scirius landing page မှာ time range = All သတ်မှတ်ပြီး probe/file name ရွေးပါ။ PCAP timestamp အဟောင်းဖြစ်ရင် Last 15 minutes မှာ မပေါ်နိုင်ပါ။ Alert မရှိရင် OpenSearch Dashboards မှ DNS/HTTP/flow events ကို စစ်ပါ။ Benign PCAP ဖြစ်လို့ IDS alert မဖြစ်တာ ပုံမှန် ဖြစ်နိုင်ပါတယ်။ Lab rule တစ်ခုနဲ့ positive detection အတွက် [Dashboard guide](../dashboard/README.md) ကိုသုံးပါ။

~~~bash
stamusctl compose ps
stamusctl compose logs --tail 100 suricata
stamusctl compose down
~~~

down က normal stop ပါ။ down -v သို့မဟုတ် config folder ဖျက်တာက data loss ဖြစ်နိုင်လို့ မသုံးပါနှင့်။

Sources: [Getting started](https://docs.clearndr.io/docs/start/getting-started/) · [Dummy interface](https://docs.clearndr.io/docs/guides/lab-setup/) · [Docker host network limitations](https://docs.docker.com/engine/network/drivers/host/).

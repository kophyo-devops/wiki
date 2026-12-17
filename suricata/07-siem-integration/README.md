# Phase 07 — Web Dashboard & SIEM Integration

← [Phase 06 — IPS Lab](../06-ips-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 08 — Production](../08-production/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [1. ဘာကို ရွေးသင့်လဲ](#section-1)
- [2. EveBox ကို Ubuntu VM ပေါ်မှာ တင်မယ်](#section-2)
  - [Step 1 — EVE log ရှိမရှိ စစ်ခြင်း](#section-2-step-1)
  - [Step 2 — Stable APT repository ထည့်ခြင်း](#section-2-step-2)
  - [Step 3 — SQLite နဲ့ log input ပြင်ခြင်း](#section-2-step-3)
  - [Step 4 — Log permission စစ်ခြင်း](#section-2-step-4)
  - [Step 5 — Service start နဲ့ Browser login](#section-2-step-5)
  - [Step 6 — Admin Dashboard အသုံးပြုခြင်း](#section-2-step-6)
- [3. Wazuh Dashboard နှင့် ချိတ်မယ်](#section-3)
- [Clear NDR Community — Full deployment and dashboard guide](./clear-ndr/README.md)
- [4. Clear NDR Community — All-in-one Solution](#section-4)
  - [Step 1 — Docker နှင့် interface စစ်ပါ](#section-4-step-1)
  - [Step 2 — stamusctl installer](#section-4-step-2)
  - [Step 3 — Initialize နှင့် start](#section-4-step-3)
  - [Step 4 — Dashboard ဝင်ခြင်း](#section-4-step-4)
- [5. Production checklist](#section-5)
- [6. ပြဿနာရှာဖွေခြင်း](#section-6)
- [ကိုးကားရန်](#section-7)

Suricata ကိုယ်တိုင်မှာ built-in Web Dashboard မပါပါဘူး။ Packet တွေကို စစ်ပြီး alert၊ DNS၊ TLS၊ HTTP နဲ့ flow event တွေကို EVE JSON ထဲ ရေးပေးတာပါ။ နေ့စဉ် monitoring ကို Browser ကနေ လုပ်နိုင်ဖို့ dashboard တစ်ခု ထပ်ချိတ်ရပါတယ်။ CLI ကို installation၊ troubleshooting နဲ့ maintenance အတွက်သာ အဓိက သုံးပါမယ်။

<a name="section-1"></a>

## 1. ဘာကို ရွေးသင့်လဲ

| Solution | သုံးရမည့်နေရာ | လုပ်နိုင်တာ |
|---|---|---|
| EveBox + SQLite | VM lab၊ sensor နည်းသော network | Alert search၊ event detail၊ triage |
| EveBox + OpenSearch / Elasticsearch | ပိုကြီးသော deployment | Sensor အများအပြား၏ event များ စုစည်းခြင်း |
| Wazuh | ရှိပြီးသား SOC / SIEM | Network alert နှင့် endpoint security event တို့ကို ဆက်စပ်စစ်ဆေးခြင်း |
| Clear NDR Community (ယခင် SELKS) | Suricata အခြေခံ NDR solution | Alert dashboard၊ rule management၊ threat hunting၊ NSM |

EveBox သည် alert management အတွက်ဖြစ်ပြီး Suricata rule/config အားလုံးကို UI ကနေ ပြင်နိုင်တဲ့ management console မဟုတ်ပါ။ Rule management ပါလိုပါက Clear NDR Community ထဲက Scirius ကို ကြည့်ပါ။ Wazuh မှာလည်း Suricata engine config အားလုံးကို တိုက်ရိုက်စီမံနိုင်မယ်လို့ မယူဆရပါ။

<a name="section-2"></a>

## 2. EveBox ကို Ubuntu VM ပေါ်မှာ တင်မယ်

Phase 02–05 ပြီးသား၊ Suricata အလုပ်လုပ်နေတဲ့ VM ကို သုံးပါမယ်။ Management IP နမူနာက 192.168.50.30 ဖြစ်ပါတယ်။

<a name="section-2-step-1"></a>

### Step 1 — EVE log ရှိမရှိ စစ်ခြင်း

```bash
sudo systemctl is-active suricata
sudo ls -lh /var/log/suricata/eve.json
sudo tail -n 1 /var/log/suricata/eve.json | jq .
```

ပထမလိုင်းက engine အလုပ်လုပ်နေသလား စစ်တာပါ။ ဒုတိယလိုင်းက log file ရှိသလား၊ size ဘယ်လောက်ရှိသလဲ ကြည့်တာပါ။ တတိယလိုင်းက နောက်ဆုံး JSON event ကို ဖတ်လွယ်အောင် ပြပေးပါတယ်။ File မရှိရင် suricata.yaml ရဲ့ eve-log output နဲ့ capture interface ကို အရင်ပြန်စစ်ပါ။

<a name="section-2-step-2"></a>

### Step 2 — Stable APT repository ထည့်ခြင်း

```bash
sudo apt update
sudo apt install -y curl
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://evebox.org/files/evebox.asc -o /etc/apt/keyrings/evebox.asc
sudo chmod 0644 /etc/apt/keyrings/evebox.asc
echo "deb [signed-by=/etc/apt/keyrings/evebox.asc] https://evebox.org/files/debian stable main" | sudo tee /etc/apt/sources.list.d/evebox.list
sudo apt update
sudo apt install -y evebox
```

curl က signing key ရယူဖို့ပါ။ install -d က keyring directory ဆောက်တာ၊ chmod က APT ဖတ်နိုင်အောင် permission သတ်မှတ်တာပါ။ deb လိုင်းက stable package source ကို သတ်မှတ်ပါတယ်။ Production မှာ key provenance နဲ့ package version ကို စစ်ပြီး change record မှာ မှတ်ထားပါ။

<a name="section-2-step-3"></a>

### Step 3 — SQLite နဲ့ log input ပြင်ခြင်း

```bash
sudo systemctl stop evebox
sudoedit /etc/default/evebox
```

အောက်က line ကို ထည့်ပါ။

```bash
EVEBOX_OPTS="--database sqlite --host 192.168.50.30 /var/log/suricata/eve.json"
```

--database sqlite က external database မလိုဘဲ local database သုံးတာပါ။ --host က management NIC ရဲ့ IP မှာသာ listen လုပ်စေတာပါ။ IP ကို ကိုယ့် VM အတိုင်းပြောင်းပါ။ နောက်ဆုံး path က Suricata ထုတ်တဲ့ event source ဖြစ်ပါတယ်။ TLS နှင့် authentication ကို မပိတ်ပါနဲ့။

<a name="section-2-step-4"></a>

### Step 4 — Log permission စစ်ခြင်း

```bash
sudo namei -l /var/log/suricata/eve.json
id evebox
getent group suricata
```

Suricata log directory ကို suricata group ဖတ်နိုင်တဲ့ installation ဖြစ်ရင်:

```bash
sudo usermod -aG suricata evebox
sudo -u evebox test -r /var/log/suricata/eve.json && echo readable
```

Group မရှိရင် အမှန်တကယ် log owner/group ကို စစ်ပြီး dedicated read permission သတ်မှတ်ပါ။ Log rotation လုပ်ပြီးလည်း ဖတ်နိုင်ရပါမယ်။ chmod 777 မသုံးပါနဲ့။

<a name="section-2-step-5"></a>

### Step 5 — Service start နဲ့ Browser login

```bash
sudo systemctl enable --now evebox
sudo systemctl status evebox --no-pager
sudo ss -lntp | grep ':5636'
sudo journalctl -u evebox -b --no-pager
```

ပထမ startup မှာ admin account နဲ့ generated password ကို service log မှာ ရှာပါ။ Password ကို chat၊ screenshot သို့မဟုတ် Git repository ထဲ မထည့်ပါနဲ့။ Management network ကနေ https://192.168.50.30:5636 ကို ဝင်ပါ။ Default self-signed certificate ကို fingerprint စစ်ပြီးမှ ယုံကြည်ပါ။ Production မှာ trusted TLS certificate သုံးပါ။ Firewall မှာ TCP 5636 ကို admin subnet မှသာ ဝင်ခွင့်ပေးပါ။

<a name="section-2-step-6"></a>

### Step 6 — Admin Dashboard အသုံးပြုခြင်း


<img src="../../assets/guide-diagrams/evebox-alerts.svg" alt="EveBox alert triage — illustrative reference" width="960" />

*UI အကြမ်းဖျဉ်း နမူနာပုံ — Official Screenshot မဟုတ်ပါ။* [Official reference](https://evebox.org/)

1. Login ဝင်ပြီး recent alerts ကို ကြည့်ပါ။
2. Time range ကို နောက်ဆုံး 15 မိနစ် ရွေးပါ။
3. Phase 05 ရဲ့ ICMP lab ကို ပြန်စမ်းပါ။
4. LAB ICMP echo request signature ကို ရှာပါ။
5. Alert ကို ဖွင့်ပြီး timestamp၊ source/destination IP၊ protocol၊ signature ID၊ severity နဲ့ flow ID ကို စစ်ပါ။
6. ပုံမှန် lab traffic ဖြစ်ကြောင်း အတည်ပြုပြီးမှ archive လုပ်ပါ။ စစ်ဆေးရန်လိုသည့် event ကို escalate လုပ်ပါ။

Menu အမည်တွေက version အလိုက် ကွာနိုင်ပါတယ်။ SQLite ကို training နှင့် sensor နည်းသော installation အတွက်သာ စတင်သုံးပါ။ Event အရေအတွက်၊ retention နှင့် query latency တိုင်းပြီး လိုအပ်ရင် OpenSearch backend နဲ့ သီးခြား server သို့ ပြောင်းပါ။

<a name="section-3"></a>

## 3. Wazuh Dashboard နှင့် ချိတ်မယ်

Wazuh server/indexer/dashboard အလုပ်လုပ်နေပြီး Suricata VM မှာ compatible Wazuh agent ကို enroll လုပ်ထားရပါမယ်။ Agent မရှိသေးရင် Wazuh Dashboard ထဲက agent deployment လမ်းညွှန်ဖြင့် OS နှင့် manager address ကို ရွေးပြီး ထုတ်ပေးသည့် install/enrollment command ကို သုံးပါ။ Manager ကို မသိဘဲ placeholder IP နဲ့ မတင်ပါနဲ့။

```bash
sudo cp -a /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.bak
sudoedit /var/ossec/etc/ossec.conf
```

ရှိပြီးသား ossec_config section ထဲမှာ အောက်က localfile block ထည့်ပါ။

```xml
<localfile>
  <log_format>json</log_format>
  <location>/var/log/suricata/eve.json</location>
</localfile>
```

localfile က agent ဖတ်မယ့် log source ဖြစ်ပါတယ်။ log_format က JSON အဖြစ် parse လုပ်ဖို့၊ location က file path ဖြစ်ပါတယ်။

```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent --no-pager
sudo tail -n 50 /var/ossec/logs/ossec.log
```

Wazuh version အသစ်များတွင် Ruleset management > Overview > Standard space မှာ suricata integration ကို ရှာပြီး Enable လုပ်ပါ။ Explore > Discover မှာ `wazuh.integration.name: suricata` နဲ့ ရှာပါ။ Threat Hunting > Findings မှာ alert ကို ဖွင့်ပြီး IP၊ timestamp၊ signature ကို စစ်ပါ။ အဟောင်း version တွင် Threat Hunting မှာ `rule.groups: suricata` ကဲ့သို့ filter သုံးရနိုင်ပါတယ်။ Field names ကို actual event JSON နဲ့ တိုက်စစ်ပါ။

<a name="section-4"></a>

> Lab, UAT, Production, official generated Docker Compose, Web UI, TLS, backup နှင့် troubleshooting အပြည့်အစုံကို [Clear NDR Community deployment guide](./clear-ndr/README.md) တွင် ကြည့်ပါ။ အောက်က နမူနာက quick overview သာ ဖြစ်ပါတယ်။

## 4. Clear NDR Community — All-in-one Solution

ဒီနည်းက အရင်တင်ထားတဲ့ standalone Suricata ပေါ် dashboard တစ်ခုထပ်ချိတ်တာ မဟုတ်ဘဲ Suricata၊ OpenSearch၊ EveBox၊ Arkime နဲ့ Scirius ပါဝင်တဲ့ သီးခြား stack ဖြစ်ပါတယ်။ Port conflict နဲ့ duplicate capture မဖြစ်ဖို့ သီးခြား Ubuntu amd64 VM ကို သုံးပါ။ Official guide က production minimum 2 cores / 9 GB RAM ဆိုပေမယ့် actual network throughput အတိုင်း sizing လုပ်ရပါမယ်။

<a name="section-4-step-1"></a>

### Step 1 — Docker နှင့် interface စစ်ပါ

```bash
docker version
docker compose version
uname -m
ip -br link
```

Docker မရှိသေးရင် [ဒီ repo ရဲ့ Docker guide](../../docker/README.md) အတိုင်း တင်ပါ။ Monitoring NIC ကို mirror traffic ရရှိအောင် အရင်ချိတ်ပါ။

<a name="section-4-step-2"></a>

### Step 2 — stamusctl installer

```bash
sudo apt install -y wget
wget https://github.com/StamusNetworks/stamusctl/releases/latest/download/stamusctl-linux-amd64
chmod +x stamusctl-linux-amd64
sudo mv stamusctl-linux-amd64 /usr/local/bin/stamusctl
mkdir -p ~/clearndr
cd ~/clearndr
```

wget က release binary ရယူပြီး chmod က executable permission ပေးပါတယ်။ Production မှာ latest URL အစား စမ်းသပ်ထားတဲ့ release version သတ်မှတ်ပါ။ ရရှိနိုင်သော checksum/signature ကို စစ်ပါ။ Docker access က root-level privilege နှင့် ဆင်တူလို့ trusted admin သာ အသုံးပြုပါ။

<a name="section-4-step-3"></a>

### Step 3 — Initialize နှင့် start

```bash
stamusctl compose init
stamusctl compose up -d
docker ps
```

init လုပ်ချိန်မှာ sniffing interface အဖြစ် monitoring NIC ကို ရွေးပါ။ config directory ဆောက်ပေးပါမယ်။ up -d က services တွေကို background မှာ စတင်တာပါ။ docker ps က container တွေ အလုပ်လုပ်သလား စစ်တာပါ။ အဲဒီ command တွေကို config directory ရဲ့ parent မှာ run ပါ။

<a name="section-4-step-4"></a>

### Step 4 — Dashboard ဝင်ခြင်း

VM management IP ရဲ့ HTTPS endpoint ကို Browser ကနေ ဝင်ပါ။ Official default login ကို isolated lab မှာသာ ပထမဆုံး အသုံးပြုပြီး password ချက်ချင်းပြောင်းပါ။ မပြောင်းမချင်း management network အပြင်သို့ မဖွင့်ပါနှင့်။ Official getting-started guide တွင် initial credentials နှင့် access instructions ပါပါတယ်။

Landing page မှာ Suricata IDS event တွေ ကြည့်နိုင်ပါတယ်။ OpenSearch Dashboards မှာ DNS၊ TLS၊ HTTP၊ flow metadata တွေ ရှာနိုင်ပါတယ်။ Scirius မှာ ruleset အခြေအနေ၊ enable/disable နှင့် rule update workflow ကို စစ်ပါ။ Arkime မှာ packet capture ဖွင့်ထားပါက သတ်မှတ်ထားသော retention အတွင်း session analysis လုပ်နိုင်ပါတယ်။ Menu နှင့် component availability ကို deployed template version အတိုင်း စစ်ပါ။

<a name="section-5"></a>

## 5. Production checklist

- Dashboard access ကို management VLAN/VPN နှင့် TLS ဖြင့် ကန့်သတ်ပါ။
- Admin နှင့် analyst account ခွဲနိုင်သည့် solution တွင် least privilege ထားပါ။
- Alert count၊ top signatures၊ source/destination၊ capture packet drops၊ ingestion delay၊ disk usage ကို တိုင်းပါ။
- Raw log၊ index၊ dashboard configuration၊ rule backup နှင့် retention ကို သီးခြားစီ သတ်မှတ်ပါ။
- Alert ကို engine မှ UI ထိ timestamp နှင့် signature_id တိုက်စစ်ပါ။
- Rule update နှင့် blocking policy ကို approval၊ staging test၊ rollback အဆင့်များဖြင့် ထိန်းပါ။
- Dashboard ပျက်သွားလျှင် Suricata detection ဆက်အလုပ်လုပ်နေသလား၊ log buffering အဆင်ပြေသလား စမ်းပါ။

<a name="section-6"></a>

## 6. ပြဿနာရှာဖွေခြင်း

| အခြေအနေ | စစ်ရမည့်နေရာ |
|---|---|
| Dashboard မဝင်နိုင် | Service status၊ bind address၊ firewall၊ TLS |
| Event မတက် | EVE log၊ file permission၊ time range၊ ingestion |
| Alert မတက် | Rule load၊ HOME_NET၊ monitor NIC traffic |
| Event မပြည့် | Mirror oversubscription၊ packet drops၊ queue/backpressure |
| Disk ပြည့် | Retention၊ log rotation၊ index lifecycle |

ဒီ guide က official documentation နှင့် တိုက်စစ်ထားသည့် draft ဖြစ်ပါတယ်။ ကိုယ်ပိုင် VM တွင် installation၊ UI login နှင့် acceptance tests ကို မလုပ်ရသေးပါ။

<a name="section-7"></a>

## ကိုးကားရန်

- [EveBox Ubuntu package](https://evebox.org/docs/install/debian/)
- [EveBox server](https://evebox.org/docs/server/)
- [Wazuh network IDS integration](https://documentation.wazuh.com/current/proof-of-concept-guide/network-ids-integration.html)
- [Clear NDR getting started](https://docs.clearndr.io/docs/start/getting-started/)

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 06 — IPS Lab](../06-ips-lab/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 08 — Production](../08-production/README.md) →

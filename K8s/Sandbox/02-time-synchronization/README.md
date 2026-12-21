# Kubernetes Sandbox · Phase 02 — Time Synchronization (Chrony)

[← Sandbox မာတိကာ](../README.md) · [Phase 01 — OS Preparation](../01-os-preparation/README.md) · [ရလဒ်မှတ်တမ်း](#sandbox-results)

**Lab အဆင့် 03** မှာ VM သုံးလုံးရဲ့ နာရီတွေကို NTP နဲ့ အချိန်ညှိမယ်။ ဥပမာ Worker တစ်လုံးမှာ Error ဖြစ်တဲ့အချိန်နဲ့ Control Plane က အဲဒီ Error ကို မှတ်ထားတဲ့အချိန်ကို Logs နှစ်ဖက်ကနေ တိုက်ကြည့်ဖို့ အချိန်ကိုက်နေဖို့ လိုပါတယ်။

| နည်းလမ်း | k8s-cp-01 | k8s-w-01 နဲ့ k8s-w-02 |
| --- | --- | --- |
| [A · Public NTP](#public) | Ubuntu NTS Server တွေဆီက အချိန်ယူမယ်။ | Worker တစ်လုံးစီက Ubuntu NTS Server တွေဆီ တိုက်ရိုက်ချိတ်မယ်။ |
| [B · Internal NTP](#internal) | Ubuntu NTS Server ဆီက အချိန်ယူပြီး Worker နှစ်လုံးကို ပြန်ပေးမယ်။ | `172.20.10.101` ကနေ အချိန်ယူမယ်။ |

**အဆင့် 03 ပြီးပါပြီ** — Sandbox မှာ [နည်းလမ်း A · Public NTP](#public) ကို သုံးထားပါတယ်။ [VM သုံးလုံးစလုံးရဲ့ စစ်ဆေးရလဒ်](#sandbox-results) ကို အောက်မှာ မှတ်ထားပါတယ်။ နည်းလမ်း B ကို Internal NTP စမ်းသပ်ချင်တဲ့အခါ ကိုးကားဖို့ ထည့်ထားပါတယ်။

## 1. VM သုံးလုံးစလုံးမှာ အရင်စစ်ပါ

```bash
hostnamectl --static
timedatectl status
command -v chronyc
systemctl is-active chrony
```

Ubuntu 26.04 မှာ ပုံမှန်အားဖြင့် Chrony ပါပြီးသားပါ။ `chronyc` မတွေ့ဘဲ Chrony package မရှိသေးရင် အောက်ပါအတိုင်း တင်ပါ။ တခြား Time Service သုံးနေပြီးသားဆိုရင် အရင်စစ်ပါ။

```bash
sudo apt update
sudo apt install chrony
sudo systemctl enable --now chrony
```

Chrony ရှိပြီး ရပ်ထားရင် `sudo systemctl enable --now chrony` ကိုပဲ သုံးပါ။ ပြီးရင် လက်ရှိ Time Source ကို ကြည့်ပါ။

```bash
chronyc tracking
chronyc -N sources -v
sudo chronyd -p | grep -E '^(server|pool|peer|sourcedir|allow|deny)[[:space:]]'
```

`-N` က Config မှာ သတ်မှတ်ထားတဲ့ နာမည်ကို ပြပေးပါတယ်။ IP နဲ့ ကြည့်ချင်ရင် `chronyc -n sources -v` သုံးပါ။ `chronyd -p` မှာ `sourcedir` လို့ ပြတဲ့ Directory တွေထဲက `.sources` ဖိုင်တွေကိုပါ စစ်ပါ။

**Timezone** ကို UTC အတိုင်း ထားလို့ရပါတယ်။ မြန်မာစံတော်ချိန်နဲ့ ပြချင်မှ `sudo timedatectl set-timezone Asia/Yangon` သုံးပါ။ Timezone ပြောင်းရုံနဲ့ NTP Sync ဖြစ်မဖြစ် မသိနိုင်ပါဘူး။

<a name="public"></a>

## 2. နည်းလမ်း A — Public NTP

VM သုံးလုံးစလုံး Internet ထွက်နိုင်ရင် တစ်လုံးစီမှာ Ubuntu ရဲ့ မူလ NTS (Network Time Security) Settings ကို အောက်ပါအတိုင်း ကြည့်ပါ။

```bash
cat /etc/chrony/sources.d/ubuntu-ntp-pools.sources
chronyc -N sources -v
sudo chronyc -N authdata
```

Ubuntu ရဲ့ မူလဖိုင်မှာ `1.ntp.ubuntu.com` ကနေ `4.ntp.ubuntu.com` အထိနဲ့ `ntp-bootstrap.ubuntu.com` ပါပါတယ်။ `sources` မှာ `^*` ပြတဲ့ Server ကို `authdata` မှာ ပြန်ရှာပါ။ `Mode` က `NTS` ဖြစ်ပြီး `KeyID`၊ `Type` နဲ့ `KLen` တန်ဖိုးတွေ သုညထက်ကြီးရင် NTS နဲ့ ချိတ်ဆက်ထားကြောင်း စစ်နိုင်ပါတယ်။

| ချိတ်မယ့်စက် | ဦးတည်ရာ | ခွင့်ပြုရမယ့် Port |
| --- | --- | --- |
| VM သုံးလုံးစလုံး | သတ်မှတ်ထားတဲ့ DNS Resolver | UDP/TCP 53 |
| VM သုံးလုံးစလုံး | Ubuntu NTS Server တွေ | TCP 4460 (NTS Key Exchange) |
| VM သုံးလုံးစလုံး | Ubuntu Time Server တွေ | UDP 123 (NTP) |

`^*` က မျှော်မှန်းထားတဲ့ Ubuntu Server ဖြစ်ပြီး အချိန်လည်း Sync ဖြစ်နေရင် Config ပြင်ဖို့ မလိုပါဘူး။ [ရလဒ်စစ်တဲ့အဆင့်](#results) ကို သွားပါ။ DHCP က Time Server ထပ်ပေးထားရင် တခြား Source တွေပါ တွေ့နိုင်ပါတယ်။

<a name="internal"></a>

## 3. နည်းလမ်း B — Internal NTP

ဒီ Sandbox မှာ သီးသန့် NTP Server မရှိသေးရင် `k8s-cp-01` ကို NTP Server အဖြစ်ပါ သုံးနိုင်ပါတယ်။ ပုံထဲက မြားတွေက Client ကနေ အချိန်တောင်းတဲ့ လမ်းကြောင်းကို ပြထားပါတယ်။

```mermaid
flowchart BT
    W1["k8s-w-01 · 172.20.10.102"] -->|"UDP 123"| CP["k8s-cp-01 · 172.20.10.101"]
    W2["k8s-w-02 · 172.20.10.103"] -->|"UDP 123"| CP
    CP -->|"UDP 123 · TCP 4460"| PUB["Ubuntu NTS servers"]
```

Control Plane က Internet အချိန်ယူဖို့ နည်းလမ်း A ထဲက DNS နဲ့ Port တွေ လိုပါတယ်။ Worker နှစ်လုံးက ဒီနည်းမှာ သာမန် NTP နဲ့ ချိတ်ပါတယ်။ `k8s-cp-01` ရပ်သွားရင် Worker နှစ်လုံးစလုံးရဲ့ တစ်ခုတည်းသော Time Source ပျောက်သွားပါမယ်။

**သီးသန့် Internal NTP Server ရှိပြီးသားဆိုရင်** အဆင့် 3.1 မှာ Backup ယူပါ။ 3.2 ကို ကျော်ပြီး 3.3 က Client Settings ကို VM သုံးလုံးစလုံးမှာ သုံးပါ။ `172.20.10.101` နေရာမှာ သီးသန့် NTP Server ရဲ့ IP ကို အစားထိုးပါ။ အဲဒီ Server က VM သုံးလုံးစလုံးကို UDP 123 နဲ့ အချိန်ပေးနိုင်ရပါမယ်။

### 3.1. မပြင်ခင် Backup ယူပါ

ပြင်မယ့် VM တစ်လုံးစီမှာ အရင်လုပ်ပါ။ အရင်က `.pre-k8s` ဖိုင်ရှိပြီးသားဆိုရင် မူလ Backup နဲ့ လက်ရှိ Config ကို တိုက်စစ်ပါ။ `cp -an` က ရှိပြီးသားဖိုင်ကို ထပ်ရေးမှာ မဟုတ်ပါဘူး။

```bash
sudo cp -an /etc/chrony/chrony.conf /etc/chrony/chrony.conf.pre-k8s
sudo diff -u /etc/chrony/chrony.conf.pre-k8s /etc/chrony/chrony.conf
```

### 3.2. Control Plane တစ်လုံးတည်းမှာ ပြင်ပါ

`k8s-cp-01` ပေါ်မှာ `chronyc -N sources -v` နဲ့ Upstream Source ရွေးထားပြီလား အရင်စစ်ပါ။ `^*` မရှိသေးရင် Upstream ဆီ ချိတ်နိုင်အောင် အရင်ဖြေရှင်းပါ။

```bash
sudo nano /etc/chrony/chrony.conf
```

မူလ Public Source တွေကို ထားပြီး ဖိုင်အဆုံးမှာ Worker နှစ်လုံးအတွက် အောက်က စာကြောင်းတွေ ထည့်ပါ။ ရှိပြီးသား `allow` နဲ့ `deny` တွေက ဘယ်စက်တွေကို ခွင့်ပြုထားသလဲ တစ်ခါတည်း စစ်ပါ။

```conf
# Kubernetes Sandbox workers
allow 172.20.10.102
allow 172.20.10.103
```

Config ဖတ်လို့ရမှ Service ကို Restart လုပ်ပြီး NTP Port နဲ့ Upstream ကို ပြန်စစ်ပါ။

```bash
sudo chronyd -p >/dev/null && sudo systemctl restart chrony
sudo ss -lunp 'sport = :123'
chronyc waitsync 30 0 0 2
chronyc -N sources -v
sudo ufw status verbose
```

`waitsync 30 0 0 2` က ၂ စက္ကန့်ခြားပြီး အကြိမ် ၃၀ အထိ စစ်ပေးပါတယ်။ အချိန်ကုန်သွားပြီး Sync မဖြစ်သေးရင် Worker တွေကို မပြောင်းခင် [ပြဿနာရှာနည်း](#troubleshooting) ကို ကြည့်ပါ။

UFW ဖွင့်ထားပြီး Worker တွေဆီက UDP 123 ကို ပိတ်ထားရင်သာ အောက်ပါ Rule တွေ ထည့်ပါ။ သီးသန့် Firewall ရှိရင် အဲဒီမှာလည်း ဒီလမ်းကြောင်းကို စစ်ပါ။

```bash
sudo ufw allow proto udp from 172.20.10.102 to 172.20.10.101 port 123
sudo ufw allow proto udp from 172.20.10.103 to 172.20.10.101 port 123
```

### 3.3. Worker နှစ်လုံးမှာ Internal NTP ကို သတ်မှတ်ပါ

`k8s-w-01` နဲ့ `k8s-w-02` မှာပဲ လုပ်ပါ။ အချိန်ပေးနေတဲ့ `k8s-cp-01` ကို သူ့ကိုယ်ပိုင် IP ဆီ ပြန်မညွှန်းပါနဲ့။

```bash
sudo nano /etc/chrony/chrony.conf
```

Internal Server တစ်လုံးတည်းကနေ အချိန်ယူဖို့ မူလ `sourcedir` စာကြောင်းနှစ်ခု ရှိတဲ့နေရာမှာ `#` ထည့်ပါ။ ပြီးမှ `server` စာကြောင်းကို တစ်ကြောင်းပဲ ထည့်ပါ။

```conf
# sourcedir /run/chrony-dhcp
# sourcedir /etc/chrony/sources.d

server 172.20.10.101 iburst
```

`iburst` က အစပိုင်းမှာ NTP Request တွေကို ခပ်စိပ်စိပ်ပို့ပြီး မြန်မြန် Sync ဖြစ်စေပါတယ်။ တခြား `server`၊ `pool`၊ `peer` သို့မဟုတ် `sourcedir` တွေ ဖွင့်ထားသေးလား အဆင့် 1 က `chronyd -p` နဲ့ ပြန်ကြည့်ပါ။ မသုံးမယ့် Time Source တွေကိုပဲ ပိတ်ပါ။ `confdir` နဲ့ ကျန်တဲ့ Settings တွေကို ထားပါ။

```bash
sudo chronyd -p >/dev/null && sudo systemctl restart chrony
chronyc waitsync 30 0 0 2
chronyc -n sources -v
```

Worker နှစ်လုံးစလုံးမှာ `^* 172.20.10.101` ကို မျှော်လင့်ပါတယ်။ Control Plane မှာလည်း အောက်ပါအတိုင်း ကြည့်ပါ။

```bash
sudo chronyc -n clients
```

`172.20.10.102` နဲ့ `172.20.10.103` က Request တွေ ရောက်လာသလား ကြည့်ပါ။ Client စာရင်းထဲ ပါတာက Request ရောက်ကြောင်း ပြပါတယ်။ Sync ဖြစ်ကြောင်းကို Worker ဘက်က `tracking` နဲ့ `sources` မှာပါ စစ်ပါ။

<a name="results"></a>

## 4. Node တစ်လုံးချင်းစီမှာ ရလဒ်စစ်ပါ

```bash
hostnamectl --static
systemctl is-active chrony
timedatectl status
chronyc tracking
chronyc -N sources -v
chronyc -n sources -v
```

| စစ်ရမယ့်အချက် | မျှော်မှန်းရလဒ် |
| --- | --- |
| `systemctl is-active chrony` | `active` |
| `timedatectl status` | `System clock synchronized: yes` |
| `chronyc tracking` | ပုံမှန်အခြေအနေမှာ `Leap status` က `Normal` ဖြစ်ပြီး `Ref time` က မကြာသေးခင်က အချိန်ဖြစ်ရမယ်။ |
| `chronyc sources` | `^*` ပြတဲ့ Source က ရွေးထားတဲ့နည်းလမ်းနဲ့ ကိုက်ရမယ်။ |

`^*` က လက်ရှိ အဓိက Source၊ `^+` က တွဲသုံးနေတဲ့ Source၊ `^-` က လောလောဆယ် မရွေးထားတဲ့ Source ပါ။ `^?` ဆိုရင် အချက်အလက် မလုံလောက်သေးတာ၊ Server ဆီ ဆက်သွယ်မရတာ ဒါမှမဟုတ် Server ကိုယ်တိုင် Sync မဖြစ်သေးတာ ဖြစ်နိုင်ပါတယ်။

<a name="sandbox-results"></a>

### Sandbox စစ်ဆေးရလဒ်

**၂၀၂၆ ဒီဇင်ဘာ ၂၁ · နည်းလမ်း A (Public NTP) · PASS (3/3)**

`chronyc -N sources -v` မှာ `^*` ပြထားတဲ့ Server နဲ့ `Reach` ကို ဖတ်ပြီး `chronyc tracking` ထဲက Node ရဲ့ `Stratum`၊ `Leap status` နဲ့ `Ref time` တို့ကို တွဲမှတ်ထားပါတယ်။

| Node | ရွေးထားတဲ့ Server (`^*`) | Reach | Node Stratum | Leap status | Ref time (UTC) |
| --- | --- | --- | --- | --- | --- |
| `k8s-cp-01` | `2.ntp.ubuntu.com` | `377` | 3 | Normal | 16:07:23 |
| `k8s-w-01` | `2.ntp.ubuntu.com` | `377` | 3 | Normal | 16:10:30 |
| `k8s-w-02` | `1.ntp.ubuntu.com` | `377` | 3 | Normal | 16:07:22 |

`Reach 377` ဆိုတာ နောက်ဆုံး ၈ ကြိမ်စလုံးမှာ Server ဆီက မှန်ကန်တဲ့ တုံ့ပြန်ချက်ရခဲ့တာပါ။ `Ref time` က Node တစ်လုံးစီမှာ Chrony က နောက်ဆုံး အချိန်ညှိဖို့ သုံးခဲ့တဲ့ တိုင်းတာချက်ရဲ့ အချိန်ပါ။ ဒီအချိန်တွေ ကွာနေတာက VM နာရီတွေ ဘယ်လောက်ကွာနေတယ်ဆိုတာကို မပြပါဘူး။

**Worker 01 ပြန်စစ်ချက်** — `grep: tracking: No such file or directory` ပေါ်ခဲ့လို့ `chronyc tracking` နဲ့ `timedatectl` ကို တစ်ကြောင်းစီ ပြန်စစ်ခဲ့ပါတယ်။ `Leap status: Normal`၊ `System clock synchronized: yes` နဲ့ `NTP service: active` ကို တွေ့ရပါတယ်။

Node သုံးလုံးစလုံးအတွက် Chrony ရဲ့ အချိန်ညှိမှုကို အတည်ပြုထားပါတယ်။ `timedatectl` ရလဒ်ကို Worker 01 မှာပဲ မှတ်တမ်းရထားပါတယ်။ NTS ချိတ်ဆက်မှုအတွက် `authdata` ရလဒ် မရသေးပါဘူး။

<a name="troubleshooting"></a>

## 5. Sync မဖြစ်ရင်

| တွေ့ရတဲ့အခြေအနေ | အရင်စစ်ရန် |
| --- | --- |
| Public Server အားလုံး `^?` ပြနေတယ် | `getent ahosts 1.ntp.ubuntu.com` နဲ့ DNS စစ်ပါ။ TCP 4460 နဲ့ UDP 123 ထွက်လို့ရမရ၊ `sudo chronyc -N authdata` မှာ NTS ချိတ်နိုင်မနိုင် ကြည့်ပါ။ |
| Worker က `172.20.10.101` ကို မရွေးဘူး | Control Plane ရဲ့ `chronyc tracking`၊ `allow` စာကြောင်း၊ UDP 123 နဲ့ Firewall ကို စစ်ပါ။ |
| Internal နည်းသုံးပေမယ့် Public Server တွေ ပေါ်နေတယ် | Worker မှာ `sourcedir`၊ DHCP ကပေးတဲ့ NTP Source နဲ့ ထပ်ဖတ်ထားတဲ့ Config တွေကို ပြန်စစ်ပါ။ |
| Restart မရဘူး | `sudo chronyd -p` နဲ့ မှားနေတဲ့ စာကြောင်းကို ရှာပြီး `sudo journalctl -u chrony -n 40 --no-pager` နဲ့ Log စစ်ပါ။ |

## 6. မူလ Configuration ပြန်ထားရန်

နည်းလမ်း B ကနေ ပြန်ပြောင်းရင် Worker နှစ်လုံးကို အရင်ပြန်ထားပါ။ သူတို့ မူလ Time Source ဆီက အချိန်ယူနိုင်ပြီဆိုမှ Control Plane ကို ပြန်ပြင်ပါ။

```bash
sudo diff -u /etc/chrony/chrony.conf.pre-k8s /etc/chrony/chrony.conf
```

Backup ယူပြီးနောက် တခြားသူပြင်ထားတဲ့ Settings ရှိရင် ဒီ Lab အတွက် ပြင်ထားတဲ့ စာကြောင်းတွေပဲ ပြန်ပြင်ပါ။ မူလ Backup ကို အပြည့်ပြန်သုံးနိုင်ရင် အောက်ပါအတိုင်း လုပ်ပါ။

```bash
sudo cp -a /etc/chrony/chrony.conf.pre-k8s /etc/chrony/chrony.conf &&
  sudo chronyd -p >/dev/null &&
  sudo systemctl restart chrony
chronyc waitsync 30 0 0 2
chronyc -N sources -v
```

Control Plane မှာ **ဒီ Lab အတွက် အသစ်ထည့်ခဲ့တဲ့ UFW Rule တွေကိုပဲ** ပြန်ဖယ်ပါ။ အရင်ကတည်းက ရှိတဲ့ Rule ကို ထားပါ။

```bash
sudo ufw status numbered
sudo ufw delete allow proto udp from 172.20.10.102 to 172.20.10.101 port 123
sudo ufw delete allow proto udp from 172.20.10.103 to 172.20.10.101 port 123
```

## ကိုးကားရန်

- [Ubuntu Server — Chrony client နဲ့ NTS](https://ubuntu.com/server/docs/how-to/networking/chrony-client/)
- [Ubuntu Server — NTP Server ပြင်ဆင်နည်း](https://ubuntu.com/server/docs/how-to/networking/serve-ntp-with-chrony/)
- [Chrony — chronyc](https://chrony-project.org/doc/4.8/chronyc.html) · [chrony.conf](https://chrony-project.org/doc/4.8/chrony.conf.html) · [chronyd](https://chrony-project.org/doc/4.8/chronyd.html)
- [Ubuntu Server — UFW](https://ubuntu.com/server/docs/how-to/security/firewalls/)

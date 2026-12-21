# Kubernetes Sandbox · Phase 01 — OS Preparation (Hostname နှင့် /etc/hosts)

[← Sandbox မာတိကာ](../README.md) · [Kubernetes မာတိကာ](../../README.md)

Ubuntu Server အသစ်တင်ထားတဲ့ VM သုံးလုံးမှာ **Hostname သတ်မှတ်ပြီး `/etc/hosts` ပြင်ဆင်မယ်။** ဒီ Lab မှာ VM သုံးလုံးရဲ့ IP Address တွေကို မူလအတိုင်း သုံးပါမယ်။

## 1. ဘယ် VM ထဲ ရောက်နေလဲ စစ်ပါ

SSH ဝင်လိုက်ရင် VM သုံးလုံးစလုံးမှာ `operations@operations` လို့ ပေါ်နိုင်ပါတယ်။ `@` ရှေ့က `operations` က Login ဝင်ထားတဲ့ User ဖြစ်ပြီး နောက်က `operations` က လက်ရှိ Hostname ပါ။ User ကို ဒီအတိုင်းထားပြီး Hostname ကိုပဲ ပြောင်းပါမယ်။

Terminal တစ်ခုချင်းစီမှာ အောက်က Command တွေ Run ပြီး `ens34` ရဲ့ IPv4 ကို ဇယားနဲ့ တိုက်စစ်ပါ။

```bash
hostnamectl --static
ip -br -4 address show dev ens34
ip route
```

| VM | IP Address | သတ်မှတ်မယ့် Hostname | Role |
| --- | --- | --- | --- |
| VM1 | `172.20.10.101` | `k8s-cp-01` | Control Plane |
| VM2 | `172.20.10.102` | `k8s-w-01` | Worker 01 |
| VM3 | `172.20.10.103` | `k8s-w-02` | Worker 02 |

Interface နာမည် မတူရင် `ip -br -4 address` နဲ့ အရင်ရှာပါ။ IP မကိုက်သေးရင် SSH ချိတ်ထားတဲ့ VM ကို ပြန်စစ်ပါ။

### OS နဲ့ VM အချက်အလက် စစ်ရန်

```bash
cat /etc/os-release
nproc
free -h
df -h /
swapon --show
ip -br link
sudo cat /sys/class/dmi/id/product_uuid
```

- `nproc`၊ `free -h` နဲ့ `df -h /` က CPU အရေအတွက်၊ RAM နဲ့ Root Filesystem မှာ နေရာဘယ်လောက်ကျန်လဲ ပြပါတယ်။
- Login ဝင်ချိန်မှာ `Swap usage: 0%` လို့ ပြပေမယ့် Swap ဖွင့်ထားနိုင်ပါတယ်။ `swapon --show` မှာ ဘာမှမပေါ်ရင် လက်ရှိ အသုံးပြုနေတဲ့ Swap Device သို့မဟုတ် Swap File မရှိပါဘူး။
- ESXi မှာ Clone ထားရင် VM သုံးလုံးရဲ့ MAC Address နဲ့ `product_uuid` ကို နှိုင်းယှဉ်ပါ။ Node တစ်လုံးနဲ့တစ်လုံး Hostname၊ MAC Address နဲ့ UUID မတူရပါဘူး။

## 2. လက်ရှိ Configuration ကို သိမ်းထားပါ

မပြင်ခင် VM တစ်လုံးစီမှာ တစ်ကြိမ်စီ လုပ်ပါ။ `-n` ထည့်ထားလို့ အမည်တူ Backup ရှိပြီးသားဆိုရင် ထပ်ရေးမှာ မဟုတ်ပါဘူး။

```bash
sudo cp -an /etc/hostname /etc/hostname.pre-k8s
sudo cp -an /etc/hosts /etc/hosts.pre-k8s
```

## 3. Hostname သတ်မှတ်ပါ

**အောက်က Command သုံးခုထဲက လက်ရှိ VM ရဲ့ IP နဲ့ ကိုက်တဲ့ တစ်ခုတည်းကိုပဲ Run ပါ။**

### VM1 · Control Plane · 172.20.10.101

```bash
sudo hostnamectl set-hostname k8s-cp-01
```

### VM2 · Worker 01 · 172.20.10.102

```bash
sudo hostnamectl set-hostname k8s-w-01
```

### VM3 · Worker 02 · 172.20.10.103

```bash
sudo hostnamectl set-hostname k8s-w-02
```

`hostnamectl --static` နဲ့ နာမည်အသစ်ကို ချက်ချင်းစစ်နိုင်ပါတယ်။ Reboot လုပ်စရာ မလိုပါဘူး။

## 4. VM သုံးလုံးစလုံးမှာ /etc/hosts ပြင်ပါ

`hostnamectl` က ကိုယ့်စက်ရဲ့ နာမည်ကို ပြောင်းပေးပါတယ်။ တခြား VM တွေက အဲဒီနာမည်နဲ့ ခေါ်နိုင်ဖို့ ဒီ Lab မှာ VM သုံးလုံးစလုံးရဲ့ `/etc/hosts` ထဲမှာ အောက်က Node သုံးခုကို အတူတူ ထည့်ပါမယ်။

```bash
sudo nano /etc/hosts
```

- `127.0.0.1 localhost`၊ IPv6 နဲ့ တခြား Service တွေ သုံးနေတဲ့ စာကြောင်းတွေကို ထားပါ။
- `127.0.1.1 operations` က အရင် Hostname အတွက်ပဲ သုံးထားရင် အဲဒီစာကြောင်းကို ဖယ်ပါ။ တခြား Alias တွေ တွဲပါရင် လိုအပ်တဲ့ Alias တွေကို ချန်ထားပါ။
- `k8s-cp-01`၊ `k8s-w-01`၊ `k8s-w-02` အတွက် စာကြောင်း ရှိပြီးသားဆိုရင် အဲဒီနေရာမှာပဲ IP ကို ပြင်ပါ။ တူညီတဲ့ နာမည်ကို Loopback IP နဲ့ VM IP နှစ်ခုလုံးမှာ မထားပါနဲ့။

**ထည့်ရမယ့် စာကြောင်းများ**

```text
# Kubernetes Cluster Nodes
172.20.10.101   k8s-cp-01
172.20.10.102   k8s-w-01
172.20.10.103   k8s-w-02
```

Nano မှာ `Ctrl + O` → `Enter` → `Ctrl + X` နဲ့ သိမ်းပြီး ထွက်ပါ။

## 5. ပြင်ပြီးရင် စစ်ပါ

### 5.1. ကိုယ့်စက်ရဲ့ Hostname

```bash
hostnamectl --static
hostname
```

Command နှစ်ခုလုံးရဲ့ ရလဒ်က လက်ရှိ VM အတွက် သတ်မှတ်ထားတဲ့ နာမည်နဲ့ ကိုက်ရပါမယ်။ Prompt အဟောင်းပဲ ပေါ်နေရင် SSH ပြန်ဝင်ပါ။ Bash သုံးနေတယ်ဆိုရင် `exec bash` နဲ့လည်း Prompt ကို ပြန်ဖွင့်နိုင်ပါတယ်။

| VM | မျှော်မှန်းထားတဲ့ Prompt |
| --- | --- |
| VM1 | `operations@k8s-cp-01:~$` |
| VM2 | `operations@k8s-w-01:~$` |
| VM3 | `operations@k8s-w-02:~$` |

### 5.2. နာမည်နဲ့ ရှာတဲ့အခါ IP မှန်မမှန်

VM သုံးလုံးစလုံးမှာ စစ်ပါ။ `getent` က စက်ရဲ့ Name Service Switch (NSS) သတ်မှတ်ချက်အတိုင်း နာမည်ကို ရှာပေးပါတယ်။

```bash
for node in k8s-cp-01 k8s-w-01 k8s-w-02; do
  ips=$(getent ahostsv4 "$node" | awk '{print $1}' | sort -u | paste -sd, -)
  printf '%-12s %s\n' "$node" "${ips:-NOT_FOUND}"
done
```

**မျှော်မှန်းထားတဲ့ ရလဒ်**

```text
k8s-cp-01    172.20.10.101
k8s-w-01     172.20.10.102
k8s-w-02     172.20.10.103
```

`NOT_FOUND` ပြနေရင်၊ တစ်ခုထက်ပိုနေရင် ဒါမှမဟုတ် `127.x.x.x` ပြနေရင် `/etc/hosts` ထဲမှာ စာလုံးပေါင်းနဲ့ ထပ်နေတဲ့ စာကြောင်းတွေကို ပြန်စစ်ပါ။

### 5.3. VM အချင်းချင်း ဆက်သွယ်နိုင်မှု

```bash
ping -c 3 k8s-cp-01
ping -c 3 k8s-w-01
ping -c 3 k8s-w-02
```

ဥပမာ VM1 မှာ စစ်ရင် `k8s-cp-01` က ကိုယ့်စက်ကိုယ် ပြန်ခေါ်တာပါ။ VM အချင်းချင်း ဆက်သွယ်နိုင်မှုအတွက် `k8s-w-01` နဲ့ `k8s-w-02` ရဲ့ အဖြေကို ကြည့်ပါ။ Worker နှစ်လုံးကနေလည်း ကျန်တဲ့ VM နှစ်လုံးစီကို ပြန်စစ်ပါ။

`ping` အောင်မြင်တာက ICMP သွားလာနိုင်ကြောင်း ပြပါတယ်။ Kubernetes အတွက် လိုအပ်တဲ့ TCP/UDP Port တွေကို သီးခြားစစ်ရပါမယ်။

## 6. ပြဿနာရှိရင်

| တွေ့ရတဲ့ လက္ခဏာ | အရင်စစ်ရမယ့်အချက် |
| --- | --- |
| `sudo: unable to resolve host` | `hostname` က ပြတဲ့နာမည်နဲ့ `/etc/hosts` ထဲမှာ ကိုယ့် VM IP ဘေးက နာမည် ကိုက်မကိုက် စစ်ပါ။ |
| IP နဲ့ Ping ရပြီး နာမည်နဲ့ မရ | `getent ahostsv4 k8s-w-01` လိုမျိုး သက်ဆိုင်ရာ Node ကို စစ်ပါ။ `/etc/nsswitch.conf` ရဲ့ `hosts:` မှာ `files` ပါမပါ ကြည့်ပါ။ |
| IP မှန်ပေမယ့် Ping မရ | `ip route`၊ ESXi Port Group၊ VLAN နဲ့ Firewall ရဲ့ ICMP စည်းမျဉ်းကို စစ်ပါ။ |
| Reboot ပြီး `/etc/hosts` ပြန်ပြောင်းသွား | Cloud-init သုံးထားရင် `manage_etc_hosts` နဲ့ သက်ဆိုင်ရာ Template ကို စစ်ပါ။ |

### မူလအတိုင်း ပြန်ထားရန်

Cluster မတည်ဆောက်ရသေးခင် Hostname မှားပြောင်းလိုက်ရင် အဆင့် ၂ မှာ သိမ်းထားတဲ့ Backup ကို အရင်စစ်ပါ။ ပြန်ပြင်ရမယ့် VM ပေါ်မှာပဲ လုပ်ပါ။ Backup သိမ်းပြီးနောက် `/etc/hosts` မှာ တခြားပြင်ဆင်ချက်တွေ ရှိရင် လိုတဲ့စာကြောင်းကိုပဲ ပြန်ပြင်ပါ။

```bash
cat /etc/hostname.pre-k8s
diff -u /etc/hosts.pre-k8s /etc/hosts
```

မူလဖိုင်ကို အပြည့်ပြန်သုံးမယ်ဆိုရင် အောက်ပါအတိုင်း လုပ်ပါ။

```bash
sudo hostnamectl set-hostname "$(cat /etc/hostname.pre-k8s)"
sudo cp -a /etc/hosts.pre-k8s /etc/hosts
hostnamectl --static
```

## ကိုးကားရန်

- [Kubernetes — Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Ubuntu Server — Static hostnames](https://ubuntu.com/server/docs/explanation/networking/configuring-networks/#static-hostnames)
- [systemd — hostnamectl](https://www.freedesktop.org/software/systemd/man/latest/hostnamectl.html)
- [cloud-init — Update the hosts file](https://docs.cloud-init.io/en/latest/reference/yaml_examples/update_etc_hosts.html)

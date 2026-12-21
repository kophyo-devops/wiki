![Server](../../assets/project-icons/server-header.svg)

# Kubernetes Sandbox — VMware ESXi Lab

VMware ESXi ပေါ်က Ubuntu Server VM သုံးလုံးနဲ့ Kubernetes Cluster တည်ဆောက်ဖို့ ပြင်ဆင်ပုံကို အဆင့်လိုက် မှတ်ထားပါတယ်။ Control Plane တစ်လုံးနဲ့ Worker နှစ်လုံး သုံးပါမယ်။

## လက်ရှိအခြေအနေ

**၂၀၂၆ ဒီဇင်ဘာ ၂၁** — VM သုံးလုံးစလုံးမှာ Ubuntu တင်ပြီး Hostname သတ်မှတ်ထားပါတယ်။ Chrony နဲ့ Ubuntu Public NTP Server တွေဆီက အချိန်ယူနေကြောင်း စစ်ဆေးပြီးပါပြီ။

| Lab အဆင့် | လမ်းညွှန် | အခြေအနေ |
| --- | --- | --- |
| 01–02 | [OS Preparation — Hostname နှင့် /etc/hosts](./01-os-preparation/README.md) | Hostname သတ်မှတ်ပြီး။ `/etc/hosts` နဲ့ VM အချင်းချင်း ဆက်သွယ်မှု စစ်ဆေးရလဒ် မမှတ်ရသေးပါ။ |
| 03 | [Time Synchronization — Chrony](./02-time-synchronization/README.md) | **PASS (3/3)** · [Public NTP စစ်ဆေးရလဒ်](./02-time-synchronization/README.md#sandbox-results) |
| 04 | Swap Configuration | **စစ်ဆေးရန် ကျန်ပါတယ်။** |

### အဆင့် 04 ကို စတင်ရန်

VM တစ်လုံးစီမှာ အောက်ပါ Command တွေနဲ့ လက်ရှိ Swap အသုံးပြုမှု၊ ဖွင့်ထားတဲ့ Swap File သို့မဟုတ် Partition နဲ့ `/etc/fstab` ထဲက Swap စာကြောင်းတွေကို စစ်ပါ။ ဒီ Command တွေက Settings ကို မပြောင်းပါဘူး။

```bash
hostnamectl --static
free -h
swapon --show
awk '!/^[[:space:]]*#/ && $3 == "swap" {print}' /etc/fstab
```

## Node စာရင်း

| VM | Role | Hostname | IPv4 | Interface |
| --- | --- | --- | --- | --- |
| VM1 | Control Plane | `k8s-cp-01` | `172.20.10.101` | `ens34` |
| VM2 | Worker 01 | `k8s-w-01` | `172.20.10.102` | `ens34` |
| VM3 | Worker 02 | `k8s-w-02` | `172.20.10.103` | `ens34` |

ဒီဇယားက Lab အတွက် သတ်မှတ်ထားတဲ့ Node စာရင်းပါ။ Cluster ထဲမှာ ဘယ် Node တွေ ပါဝင်နေပြီလဲဆိုတာကို `kubeadm init` နဲ့ `kubeadm join` လုပ်ပြီးမှ `kubectl get nodes -o wide` နဲ့ စစ်ပါ။

[← Kubernetes မာတိကာ](../README.md) · [Wiki မာတိကာ](../../Readme.md)

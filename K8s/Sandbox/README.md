![Server](../../assets/project-icons/server-header.svg)

# Kubernetes Sandbox — VMware ESXi Lab

VMware ESXi ပေါ်က Ubuntu Server VM သုံးလုံးနဲ့ Kubernetes Cluster တည်ဆောက်ဖို့ ပြင်ဆင်ပုံကို အဆင့်လိုက် မှတ်ထားပါတယ်။ Control Plane တစ်လုံးနဲ့ Worker နှစ်လုံး သုံးပါမယ်။

## လက်ရှိအခြေအနေ

**၂၀၂၆ ဒီဇင်ဘာ ၂၁** အထိ VM သုံးလုံးစလုံးမှာ Ubuntu တင်ပြီး Hostname သတ်မှတ်ပြီးပါပြီ။ အခုဆက်လုပ်ရမယ့်အဆင့်က Chrony နဲ့ အချိန်ညှိပြီး Node တစ်လုံးစီက ဘယ် Server ဆီကနေ အချိန်ယူနေသလဲ စစ်ဖို့ပါ။

| Lab အဆင့် | လမ်းညွှန် | အခြေအနေ |
| --- | --- | --- |
| 01–02 | [OS Preparation — Hostname နှင့် /etc/hosts](./01-os-preparation/README.md) | Hostname သတ်မှတ်ပြီး။ `/etc/hosts` နဲ့ VM အချင်းချင်း ဆက်သွယ်မှု စစ်ဆေးရလဒ် မမှတ်ရသေးပါ။ |
| 03 | [Time Synchronization — Chrony](./02-time-synchronization/README.md) | Public NTP နဲ့ Internal NTP နည်းနှစ်မျိုး ရေးထားပါတယ်။ အသုံးပြုတဲ့နည်းနဲ့ Sync ရလဒ်ကို အတည်ပြုရန် ကျန်ပါတယ်။ |
| 04 | Swap Configuration | Chrony စစ်ပြီးရင် ဆက်လုပ်ရန်။ |

**ပြန်စမယ့်နေရာ** — VM သုံးလုံးစလုံးမှာ `chronyc tracking` နဲ့ `chronyc -N sources -v` ကို စစ်ပါ။ [Node အလိုက် စစ်ဆေးရလဒ် မှတ်ရန်](./02-time-synchronization/README.md#results)

## Node စာရင်း

| VM | Role | Hostname | IPv4 | Interface |
| --- | --- | --- | --- | --- |
| VM1 | Control Plane | `k8s-cp-01` | `172.20.10.101` | `ens34` |
| VM2 | Worker 01 | `k8s-w-01` | `172.20.10.102` | `ens34` |
| VM3 | Worker 02 | `k8s-w-02` | `172.20.10.103` | `ens34` |

ဒီဇယားက Lab အတွက် သတ်မှတ်ထားတဲ့ Node စာရင်းပါ။ Cluster ထဲမှာ ဘယ် Node တွေ ပါဝင်နေပြီလဲဆိုတာကို `kubeadm init` နဲ့ `kubeadm join` လုပ်ပြီးမှ `kubectl get nodes -o wide` နဲ့ စစ်ပါ။

[← Kubernetes မာတိကာ](../README.md) · [Wiki မာတိကာ](../../Readme.md)

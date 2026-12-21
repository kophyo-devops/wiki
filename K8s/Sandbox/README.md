![Server](../../assets/project-icons/server-header.svg)

# Kubernetes Sandbox — VMware ESXi Lab

VMware ESXi ပေါ်က Ubuntu Server VM သုံးလုံးနဲ့ Kubernetes Cluster တည်ဆောက်ဖို့ ပြင်ဆင်ပုံကို အဆင့်လိုက် မှတ်ထားပါတယ်။ Control Plane တစ်လုံးနဲ့ Worker နှစ်လုံး သုံးပါမယ်။

## မာတိကာ

| အဆင့် | လမ်းညွှန် | စစ်ဆေးရမယ့်အချက် |
| --- | --- | --- |
| 01 | [OS Preparation — Hostname နှင့် /etc/hosts](./01-os-preparation/README.md) | VM တစ်လုံးစီမှာ ကိုယ်ပိုင် Hostname ရှိပြီး Node နာမည် သုံးခုလုံးကို သက်ဆိုင်ရာ IPv4 လိပ်စာနဲ့ တွဲရှာနိုင်ရမယ်။ |

## Node စာရင်း

| VM | Role | Hostname | IPv4 | Interface |
| --- | --- | --- | --- | --- |
| VM1 | Control Plane | `k8s-cp-01` | `172.20.10.101` | `ens34` |
| VM2 | Worker 01 | `k8s-w-01` | `172.20.10.102` | `ens34` |
| VM3 | Worker 02 | `k8s-w-02` | `172.20.10.103` | `ens34` |

ဒီဇယားက Lab အတွက် သတ်မှတ်ထားတဲ့ Node စာရင်းပါ။ Cluster ထဲမှာ ဘယ် Node တွေ ပါဝင်နေပြီလဲဆိုတာကို `kubeadm init` နဲ့ `kubeadm join` လုပ်ပြီးမှ `kubectl get nodes -o wide` နဲ့ စစ်ပါ။

[← Kubernetes မာတိကာ](../README.md) · [Wiki မာတိကာ](../../Readme.md)

# Phase 05 — IDS Lab

← [Phase 04 — User Guide](../04-user-guide/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 06 — IPS Lab](../06-ips-lab/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Lab Topology](#topology)
- [Detection Test](#detection-test)
- [Expected Result & Troubleshooting](#troubleshooting)

<a name="topology"></a>

## Lab Topology

Client VM (192.168.50.10)၊ Server VM (192.168.50.20) နဲ့ Suricata VM ကို isolated virtual network မှာ ထားပါ။ Suricata monitor NIC ကို virtual switch port mirroring ဖြင့် client/server traffic ရရှိအောင် ပြင်ပါ။ Mirror မလုပ်နိုင်လျှင် Suricata ကို server VM ပေါ်မှာ စမ်းလို့ရပါတယ်။

<img src="../assets/architecture.svg" alt="IDS lab network" width="960" />

<a name="detection-test"></a>

## Detection Test

Phase 04 ရဲ့ ICMP rule ကို ထည့်ပြီး client VM ကနေ ping -c 3 192.168.50.20 လုပ်ပါ။ Sensor မှာ:

```bash
sudo tcpdump -ni ens192 icmp
sudo tail -n 100 /var/log/suricata/eve.json | jq 'select(.event_type=="alert" and .alert.signature_id==1000001)'
```

<a name="troubleshooting"></a>

## Expected Result & Troubleshooting

Expected: ping အောင်မြင်ပြီး alert ရှိရမယ်။ Alert မရှိလျှင် mirror၊ NIC၊ HOME_NET၊ rule load နဲ့ packet counters အစဉ်လိုက် စစ်ပါ။

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 04 — User Guide](../04-user-guide/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 06 — IPS Lab](../06-ips-lab/README.md) →

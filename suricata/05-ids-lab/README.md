# Phase 05 — IDS Lab

Client VM (192.168.50.10)၊ Server VM (192.168.50.20) နဲ့ Suricata VM ကို isolated virtual network မှာ ထားပါ။ Suricata monitor NIC ကို virtual switch port mirroring ဖြင့် client/server traffic ရရှိအောင် ပြင်ပါ။ Mirror မလုပ်နိုင်လျှင် Suricata ကို server VM ပေါ်မှာ စမ်းလို့ရပါတယ်။

<img src="../assets/architecture.svg" alt="IDS lab network" width="960" />

Phase 04 ရဲ့ ICMP rule ကို ထည့်ပြီး client VM ကနေ ping -c 3 192.168.50.20 လုပ်ပါ။ Sensor မှာ:

```bash
sudo tcpdump -ni ens192 icmp
sudo tail -n 100 /var/log/suricata/eve.json | jq 'select(.event_type=="alert" and .alert.signature_id==1000001)'
```

Expected: ping အောင်မြင်ပြီး alert ရှိရမယ်။ Alert မရှိလျှင် mirror၊ NIC၊ HOME_NET၊ rule load နဲ့ packet counters အစဉ်လိုက် စစ်ပါ။

[မာတိကာ](../README.md)

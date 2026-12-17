# Phase 04 — User Guide

Rule မှာ action၊ protocol၊ source၊ destination၊ direction နဲ့ options ပါတယ်။ Local rule ကို /etc/suricata/rules/local.rules ထဲမှာထားပြီး YAML ရဲ့ rule-files စာရင်းထဲမှာ absolute path အနေနဲ့ ထပ်ထည့်ပါ။ Directory မရှိလျှင် sudo mkdir -p /etc/suricata/rules လုပ်ပါ။

```text
alert icmp any any -> $HOME_NET any (msg:"LAB ICMP echo request"; itype:8; sid:1000001; rev:1;)
```

```bash
sudo suricata-update
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl restart suricata
sudo tail -F /var/log/suricata/fast.log
sudo tail -F /var/log/suricata/eve.json | jq --unbuffered 'select(.event_type=="alert") | {timestamp,src_ip,dest_ip,signature:.alert.signature}'
```

Alert တစ်ခုတွေ့ရင် source/destination၊ timestamp၊ signature နဲ့ flow_id ကို စစ်ပါ။ Alert တက်တာနဲ့ attack အောင်မြင်တယ်လို့ မဆုံးဖြတ်ပါနဲ့။ False positive ကို တိုင်းတာပြီးမှ rule ကို ပြင်ပါ။

[မာတိကာ](../README.md)

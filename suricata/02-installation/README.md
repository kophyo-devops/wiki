# Phase 02 — Installation

Ubuntu 24.04 LTS VM ကို သုံးပါ။ Lab အတွက် 2–4 vCPU၊ 4–8 GB RAM နဲ့ 40 GB disk ကို စတင်နမူနာအဖြစ် သတ်မှတ်နိုင်ပါတယ်။ Production sizing မဟုတ်ပါ။

```bash
cat /etc/os-release
ip -br link
sudo apt update
sudo apt install -y suricata jq tcpdump
suricata -V
suricata --build-info
sudo systemctl stop suricata
sudo cp -a /etc/suricata/suricata.yaml /etc/suricata/suricata.yaml.bak
sudo suricata-update
```

Package repository မှာ suricata-update သီးသန့်ရှိလျှင် apt install suricata-update လုပ်ပါ။ Official stable PPA ကို အသုံးပြုမယ်ဆိုရင် Ubuntu release support ကို စစ်ပြီးမှ repository ထည့်ပါ။ အရင်ဆုံး Phase 03 မှာ interface နဲ့ HOME_NET သတ်မှတ်ပါ။

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl enable --now suricata
sudo systemctl status suricata --no-pager
sudo journalctl -u suricata -n 50 --no-pager
```

[မာတိကာ](../README.md)

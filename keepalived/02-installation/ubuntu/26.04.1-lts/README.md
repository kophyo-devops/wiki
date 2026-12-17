# Ubuntu 26.04.1 LTS — Keepalived Installation

[Keepalived မာတိကာ](../../../README.md#toc) · [OS Installation](../../README.md)

## 1. Prerequisites

VM နှစ်စက်လုံးမှာ Ubuntu 26.04.1 LTS၊ sudo access၊ static IPv4၊ time sync၊ console access နှင့် တူညီသော VIP subnet ရှိရန်လိုပါတယ်။ Lab IP: LB01 192.168.50.10/24၊ LB02 192.168.50.11/24၊ VIP 192.168.50.100/24။ NIC အမည်ကို actual OS အတိုင်း သတ်မှတ်ပါ။

```bash
cat /etc/os-release
ip -br addr
ip route
timedatectl
```

OS codename resolute ဟုတ်မဟုတ် စစ်ပါ။ 26.04.1 သည် 26.04 LTS ၏ point release ဖြစ်ပြီး APT repository suite က resolute ပဲ ဖြစ်ပါတယ်။ 24.04 repository ကို ရောမသုံးပါနှင့်။

## 2. Package installation

Node နှစ်စက်လုံးတွင် run ပါ။

```bash
sudo apt update
apt-cache policy keepalived
sudo apt install -y keepalived curl tcpdump
keepalived --version
keepalived --help
sudo systemctl stop keepalived
sudo systemctl cat keepalived
sudo ls -la /etc/keepalived
```

Repository တွင် package မတွေ့လျှင် official Ubuntu package sources ကို စစ်ပါ။ မသိရသော third-party repository မထည့်ပါနှင့်။ ရှိပြီးသား service ကို stop လုပ်ခြင်းက production VIP ကို ထိခိုက်နိုင်လို့ ဒီအဆင့်သည် lab/new node အတွက်သာ ဖြစ်ပါတယ်။

## 3. Firewall and network

VRRP သည် IP protocol 112 ဖြစ်ပြီး TCP/UDP port 112 မဟုတ်ပါ။ Unicast peers နှစ်စက်ကြား protocol 112 ကိုသာ allow လုပ်ပါ။ Client မှ VIP ဆီ application port 80/443 ကို approved network အတိုင်း သီးခြား allow လုပ်ပါ။

UFW အသုံးပြုလျှင် sudo ufw status verbose ဖြင့် policy စစ်ပါ။ UFW CLI ၏ TCP/UDP port rule ဖြင့် VRRP ကို မဖွင့်နိုင်ပါ။ Organization-managed nftables/iptables policy သို့ UFW before-rules တွင် peer-specific IP protocol rule ထည့်ရန် network owner နှင့် ညှိပါ။ Firewall အကုန်မပိတ်ပါနှင့်။

## 4. Configuration and validation

[Common VRRP configuration](../../../03-configuration/README.md) မှ config ကို Node အလိုက်ပြင်ပြီး installed version ၏ man keepalived.conf နှင့် keepalived --help ကို စစ်ပါ။ Config test option မပါသော legacy build တွင် isolated VM console မှ foreground run နှင့် logs သုံး၍ စစ်ပြီးမှ service start လုပ်ပါ။

```bash
sudo systemctl enable --now keepalived
sudo systemctl status keepalived --no-pager
ip -br addr
sudo journalctl -u keepalived -n 50 --no-pager
```

VIP တစ်စက်တည်းမှာ ရှိရပါမယ်။ [UAT test matrix](../../../04-uat/README.md) အောင်မှ production သို့ ဆက်သွားပါ။

## References

- [Ubuntu 26.04.1 LTS release announcement](https://lists.ubuntu.com/archives/ubuntu-announce/2026-August/000326.html)

- [OS package / vendor reference](https://packages.ubuntu.com/resolute/keepalived)
- [Keepalived configuration manual](https://www.keepalived.org/documentation/keepalived-conf/)

ဒီနမူနာကို actual VM တွင် မစမ်းသပ်ရသေးပါ။

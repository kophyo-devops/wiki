# Oracle Linux 9.3 — Keepalived Installation

[Keepalived မာတိကာ](../../../README.md#toc) · [OS Installation](../../README.md)

## 1. Prerequisites

VM နှစ်စက်လုံးမှာ Oracle Linux 9.3၊ sudo access၊ static IPv4၊ time sync၊ console access နှင့် တူညီသော VIP subnet ရှိရန်လိုပါတယ်။ Lab IP: LB01 192.168.50.10/24၊ LB02 192.168.50.11/24၊ VIP 192.168.50.100/24။ NIC အမည်ကို actual OS အတိုင်း သတ်မှတ်ပါ။

```bash
cat /etc/os-release
ip -br addr
ip route
timedatectl
```

Oracle Linux official enabled repositories မှသာ package ယူပါ။ 9.3 ကို historical compatibility lab အဖြစ်သာ သတ်မှတ်ပါ။ လက်ရှိ OL9 repositories က နောက်ဆုံး update level packages ယူလာနိုင်သဖြင့် 9.3 အတိုင်း freeze ဖြစ်မယ်လို့ မယူဆပါနှင့်။ Production အတွက် security updates ရရှိသော update level သုံးပါ။

## 2. Package installation

Node နှစ်စက်လုံးတွင် run ပါ။

```bash
sudo dnf repolist
sudo dnf info keepalived
sudo dnf install -y keepalived curl tcpdump
keepalived --version
keepalived --help
sudo systemctl stop keepalived
sudo systemctl cat keepalived
sudo ls -la /etc/keepalived
```

Repository တွင် package မတွေ့လျှင် Oracle Yum Server / ULN repositories ကို စစ်ပါ။ မသိရသော third-party repository မထည့်ပါနှင့်။ ရှိပြီးသား service ကို stop လုပ်ခြင်းက production VIP ကို ထိခိုက်နိုင်လို့ ဒီအဆင့်သည် lab/new node အတွက်သာ ဖြစ်ပါတယ်။

## 3. Firewall and network

VRRP သည် IP protocol 112 ဖြစ်ပြီး TCP/UDP port 112 မဟုတ်ပါ။ Unicast peers နှစ်စက်ကြား protocol 112 ကိုသာ allow လုပ်ပါ။ Client မှ VIP ဆီ application port 80/443 ကို approved network အတိုင်း သီးခြား allow လုပ်ပါ။

firewalld active ဖြစ်လျှင် actual interface zone ကို firewall-cmd --get-active-zones ဖြင့် စစ်ပါ။ ဥပမာ zone public နှင့် LB01 အတွက် peer 192.168.50.11 ကို allow:

```bash
sudo firewall-cmd --zone=public --add-rich-rule='rule family="ipv4" source address="192.168.50.11/32" protocol value="112" accept'
```

LB02 တွင် source 192.168.50.10 သုံးပါ။ Test အောင်လျှင် approved rule ကို --permanent နှင့် ပြန်ထည့်ပါ။ Actual zone အတိုင်းပြောင်းရန်လိုပါတယ်။ SELinux ကို enforcing ထားပြီး denial ရှိလျှင် audit log/policy စစ်ပါ။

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

- [Oracle Linux 9 package repositories](https://yum.oracle.com/oracle-linux-9.html)

- [OS package / vendor reference](https://docs.oracle.com/en/operating-systems/oracle-linux/9/relnotes9.3/index.html)
- [Keepalived configuration manual](https://www.keepalived.org/documentation/keepalived-conf/)

ဒီနမူနာကို actual VM တွင် မစမ်းသပ်ရသေးပါ။

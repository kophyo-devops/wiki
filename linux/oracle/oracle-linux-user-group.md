# Oracle Linux: User and Group

ဒီစက်မှာ user တစ်ယောက် ဆောက်ချင်ရင်၊ group ဆောက်ချင်ရင်၊ ရှိပြီးသား group မှာ permission ကပ်ချင်ရင်၊ user ကို group ထဲထည့်ချင်ရင်၊ ပြီးရင် ပြန်ဖျက်ချင်ရင် ဒီ note အတိုင်း လုပ်လို့ရပါတယ်။ ရှိပြီးသား user ရဲ့ နာမည်ကို ဥပမာအဖြစ် မသုံးထားပါဘူး။

နာမည်သုံးခုကိုပဲ လဲလိုက်ရင် ကျန်တဲ့ command တွေကို ကူးပြီး ရိုက်လို့ရပါတယ်။

| နေရာ | ဘာထည့်မလဲ |
|---|---|
| `NEWUSER` | login name |
| `GROUPNAME` | group name |
| `/path` | permission ပေးမယ့် directory |

`root` နဲ့ ရှိပြီးသား system account တွေကိုတော့ မဖျက်သင့်ပါဘူး။ `wheel` နဲ့ `developers` ကိုလည်း မဖျက်သင့်ပါဘူး။ `network-engineers` က GID `1006` နဲ့ ရှိပြီးသားဖြစ်ပါတယ်။ sudoers file မရှိသေးရင် အပိုင်း 3 ကနေ ဆက်လုပ်လို့ရပါတယ်။

`chmod` ဂဏန်းက နေရာတိုင်းမှာ အဓိပ္ပာယ်တူပါတယ်။ ပထမလုံးက owner၊ ဒုတိယလုံးက group၊ တတိယလုံးက others ဖြစ်ပါတယ်။ `4` က read၊ `2` က write၊ `1` က directory ထဲ ဝင်ခွင့်ဖြစ်ပြီး file ဆိုရင် execute ဖြစ်ပါတယ်။ `440` ဆိုရင် owner က read လုပ်လို့ရပြီး group ကလည်း read လုပ်လို့ရပါတယ်။ `600` ဆိုရင် owner တစ်ယောက်တည်း read ရော write ရော လုပ်လို့ရပါတယ်။ `700` ဆိုရင် owner တစ်ယောက်တည်း read၊ write၊ directory ထဲ ဝင်လို့ရပါတယ်။

## 1. User create

```bash
useradd -m -s /bin/bash NEWUSER
```

`useradd` က user အသစ်တစ်ယောက် ဖွင့်ပေးတဲ့ command ဖြစ်ပါတယ်။ `/etc/passwd` နဲ့ `/etc/shadow` ထဲကို ရောက်သွားပါတယ်။ နာမည်တူ primary group ကိုလည်း တစ်ခါတည်း ဆောက်ပေးပါတယ်။

`-m` က home directory ကိုပါ ဆောက်ခိုင်းတာဖြစ်ပြီး၊ နေရာက `/home/NEWUSER` ဖြစ်ပါတယ်။

`-s` က login ဝင်လာရင် သုံးမယ့် shell ကို ပြောတာဖြစ်ပါတယ်။ နောက်က `/bin/bash` က အဲဒီ shell ဖြစ်ပါတယ်။

`NEWUSER` နေရာမှာ တကယ့် login name ကို ထည့်ပေးပါ။

```bash
passwd -l NEWUSER
```

`passwd` က password ကို ကိုင်တွယ်တဲ့ command ဖြစ်ပါတယ်။ `-l` က lock လုပ်တာဖြစ်ပြီး၊ `/etc/shadow` ထဲက hash ရှေ့မှာ `!` တက်သွားပါတယ်။ အဲဒီအခါ password နဲ့ login ဝင်လို့ မရတော့ပါဘူး။ `NEWUSER` က lock လုပ်မယ့် user ဖြစ်ပါတယ်။

```bash
chage -d "$(date +%F)" -M -1 -m 0 -E -1 -I -1 NEWUSER
```

`chage` က password expiry နဲ့ account expiry ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။

`-d` က password ကို နောက်ဆုံးပြောင်းခဲ့တဲ့နေ့ ဖြစ်ပါတယ်။ `"$(date +%F)"` ထဲက `$( )` က အထဲက command ကို အရင် run ပြီး၊ ရလဒ်ကို ဒီနေရာမှာ ထည့်ပေးတာဖြစ်ပါတယ်။ `date` က ဒီနေ့ကို ပြတာဖြစ်ပြီး၊ `+%F` က `2026-12-02` ပုံစံနဲ့ ပြခိုင်းတာဖြစ်ပါတယ်။ quote က ရလဒ်ကို စာတစ်ခန်းတည်းအဖြစ် ပို့ပေးပါတယ်။

`-M -1` က password သက်တမ်းရဲ့ အများဆုံးရက်ကို ဖယ်တာဖြစ်ပါတယ်။ `-1` ဆိုရင် သက်တမ်းမကုန်ပါဘူး။ `-m 0` က password တစ်ခါပြောင်းပြီးရင် နောက်တစ်ခါပြောင်းဖို့ စောင့်ရမယ့် အနည်းဆုံးရက်ဖြစ်ပါတယ်။ `0` ဆိုရင် ဒီနေ့ပဲ ပြန်ပြောင်းလို့ရပါတယ်။ `-E -1` က account expiry ကို မထားတာဖြစ်ပါတယ်။ `-I -1` က password ကုန်ပြီးမှ account ပါ ပိတ်မယ့်ရက်ကို မထားတာဖြစ်ပါတယ်။

ဒီစက်ရဲ့ default က 90 ရက်ဖြစ်ပါတယ်။ ဒီ command ကို မရိုက်ရင် ရက်စေ့သွားတဲ့အခါ key မှန်လည်း ဝင်လို့မရနိုင်ပါဘူး။

```bash
id NEWUSER
passwd -S NEWUSER
```

`id` က UID၊ primary GID၊ ပါနေတဲ့ group တွေကို ပြပေးပါတယ်။ `passwd -S` က password အခြေအနေကို ပြပေးပါတယ်။ `LK` ပေါ်လာရင် lock ဖြစ်နေပါပြီ။

## 2. Group create

```bash
getent group GROUPNAME
```

`getent` က system ထဲက နာမည်ကို လှန်ကြည့်တဲ့ command ဖြစ်ပါတယ်။ `group` က group list ထဲမှာ ရှာခိုင်းတာဖြစ်ပြီး၊ `GROUPNAME` က ရှာမယ့်နာမည်ဖြစ်ပါတယ်။ တစ်ကြောင်းထွက်လာရင် ရှိပြီးသားဖြစ်လို့ `groupadd` ကို ထပ်မရိုက်ပါနဲ့။

```bash
groupadd GROUPNAME
```

`groupadd` က `/etc/group` နဲ့ `/etc/gshadow` ထဲကို group ထည့်ပေးပါတယ်။ နာမည်ကို `GROUPNAME` နေရာမှာ ထားပေးပါ။ GID ကို မပေးရင် `1000` ကစပြီး လွတ်နေတဲ့ နံပါတ်ကို စက်က ပေးပါတယ်။

ဒီအချိန်မှာ group ပဲ ရှိပါသေးတယ်။ sudo permission လည်း မပါသေးပါဘူး။ directory permission လည်း မပါသေးပါဘူး။

```bash
getent group GROUPNAME
```

`GROUPNAME:x:GID:` ဆိုရင် ရပါပြီ။ `x` က group password ကို သီးသန့် file မှာ ထားတယ်လို့ ပြတာဖြစ်ပါတယ်။ နောက်က ဂဏန်းက GID ဖြစ်ပါတယ်။ နောက်ဆုံးကွက်ဗလာဆိုရင် member မရှိသေးပါဘူး။

## 3. ရှိပြီးသား group မှာ permission ကပ်ခြင်း

Permission နှစ်မျိုးရှိပါတယ်။ command သုံးခွင့်က sudoers file ဖြစ်ပြီး၊ directory သုံးခွင့်က ACL ဖြစ်ပါတယ်။

### sudo permission

ဥပမာက ရှိပြီးသား `network-engineers` ဖြစ်ပါတယ်။ တခြား group အတွက်လုပ်မယ်ဆိုရင် file name နဲ့ `%` နောက်က နာမည်ကို လဲပေးပါ။ command list ကိုလည်း အဲဒီအလုပ်နဲ့ ကိုက်အောင် လဲလို့ရပါတယ်။

```bash
cat > /etc/sudoers.d/network-engineers << 'EOF'
```

`cat` က ပေးလိုက်တဲ့ စာကို ထုတ်ပေးပါတယ်။ `>` က အဲဒီစာကို file ထဲ ရေးပေးပါတယ်။ file ရှိပြီးသားဆိုရင် အဟောင်းပျက်ပြီး အသစ်ဖြစ်သွားပါမယ်။ path က sudo က ထပ်ဖတ်တဲ့ rule file ဖြစ်ပါတယ်။

`<< 'EOF'` က နောက်ထပ်ရိုက်မယ့် စာကြောင်းတွေကို ဒီ command ရဲ့ စာအဖြစ် ယူတာဖြစ်ပါတယ်။ `EOF` တစ်ကြောင်းတည်း တွေ့မှ ရပ်ပါတယ်။ `EOF` ကို quote ထားလို့ အထဲက `$` ကို shell က မဖွင့်ပါဘူး။

```text
Cmnd_Alias NETWORK = /usr/bin/nmcli, /usr/bin/firewall-cmd, /usr/sbin/tcpdump, /usr/sbin/ip, /usr/bin/systemctl reload NetworkManager, /usr/bin/systemctl restart NetworkManager, /usr/bin/systemctl reload NetworkManager.service, /usr/bin/systemctl restart NetworkManager.service, /usr/bin/systemctl reload firewalld, /usr/bin/systemctl restart firewalld, /usr/bin/systemctl reload firewalld.service, /usr/bin/systemctl restart firewalld.service
```

- `Cmnd_Alias` က command list တစ်ခုကို နာမည်ပေးတဲ့ sudo keyword ဖြစ်ပါတယ်။
- `NETWORK` က အဲဒီနာမည်ဖြစ်ပြီး၊ အောက်စာကြောင်းမှာ ပြန်ခေါ်ပါမယ်။
- `=` က နာမည်နဲ့ list ကို ချိတ်ပေးတာဖြစ်ပါတယ်။
- `/usr/bin/nmcli` က NetworkManager ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။
- `/usr/bin/firewall-cmd` က firewalld ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။
- `/usr/sbin/tcpdump` က packet ဖမ်းတဲ့ command ဖြစ်ပါတယ်။
- `/usr/sbin/ip` က IP နဲ့ route ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။
- comma က command တစ်ခုနဲ့ နောက်တစ်ခုကို ခွဲပေးတာဖြစ်ပါတယ်။
- `/usr/bin/systemctl` က service ကို ဖွင့်ပိတ်တဲ့ command ဖြစ်ပါတယ်။
- `reload` က service ကို မပိတ်ဘဲ config ကို ပြန်ဖတ်ခိုင်းတာဖြစ်ပါတယ်။
- `restart` က service ကို ရပ်ပြီး ပြန်ဖွင့်တာဖြစ်ပါတယ်။
- `NetworkManager` နဲ့ `firewalld` က ခွင့်ပြုထားတဲ့ service ဖြစ်ပါတယ်။
- `.service` က systemd name အပြည့်ဖြစ်ပါတယ်။ နာမည်တိုရော နာမည်အပြည့်ရော ရအောင် နှစ်မျိုးလုံး ထည့်ထားပါတယ်။

`systemctl` နောက်က စာလုံးတစ်လုံး မတူရင် sudo က ပယ်ပါတယ်။ `sshd` ကို restart လုပ်ခွင့်က ဒီ list မှာ မပါပါဘူး။

```text
%network-engineers ALL=(root) NOPASSWD: NETWORK
```

- `%` က နောက်က နာမည်ကို group အနေနဲ့ ယူတာဖြစ်ပါတယ်။
- `network-engineers` က permission ရမယ့် group ဖြစ်ပါတယ်။
- `ALL` က ဒီ file ကို ဖတ်တဲ့ စက်တိုင်းမှာ rule ကို သုံးမယ်လို့ ပြောတာဖြစ်ပါတယ်။
- `=(root)` က command ကို root အနေနဲ့ run ခွင့်ပေးတာဖြစ်ပါတယ်။
- `NOPASSWD:` က password မတောင်းပါဘူး။ account ကို lock ထားလို့ password ရိုက်လို့မရပါဘူး။
- `NETWORK` က အပေါ်က alias ဖြစ်ပြီး၊ အဲဒီ list ထဲက command တွေကိုပဲ run လို့ရပါတယ်။

```text
EOF
```

ဒီစာကြောင်းက file ထဲ မဝင်ပါဘူး။ `cat` ကို ရပ်ဖို့ ရိုက်တဲ့ စာကြောင်းဖြစ်ပါတယ်။

```bash
chmod 440 /etc/sudoers.d/network-engineers
```

`chmod` က ဘယ်သူ read လုပ်လို့ရမလဲ၊ ဘယ်သူ write လုပ်လို့ရမလဲ သတ်မှတ်တဲ့ command ဖြစ်ပါတယ်။ `440` မှာ write မပါပါဘူး။ sudo က write လုပ်လို့ရနေတဲ့ file ကို လက်မခံပါဘူး။

```bash
restorecon -v /etc/sudoers.d/network-engineers
```

`restorecon` က SELinux context ကို ဒီ file မျိုးအတွက် ထားရမယ့် default အတိုင်း ပြန်တပ်ပေးပါတယ်။ `-v` က ဘာပြောင်းသွားလဲ ပြခိုင်းတာဖြစ်ပါတယ်။ context မှားနေရင် sudo က file ကို လျစ်လျူရှုနိုင်ပါတယ်။

```bash
visudo -cf /etc/sudoers.d/network-engineers
visudo -c
```

`visudo` က sudo rule ရဲ့ စာလုံးပေါင်းကို စစ်တဲ့ command ဖြစ်ပါတယ်။ `-c` က ပြင်ခွင့်မဖွင့်ဘဲ စစ်ရုံပါ။ `-f` က ဘယ် file ကို စစ်မလဲ ပြောတာဖြစ်ပါတယ်။ ဒုတိယ command မှာ `-f` မပါလို့ `/etc/sudoers` ရော `/etc/sudoers.d` ထဲက file အားလုံးကို စစ်ပါတယ်။

`parsed OK` မပေါ်ရင် အောက်က command နဲ့ ဖျက်ပြီး ပြန်ရေးပါ။

```bash
rm /etc/sudoers.d/network-engineers
```

`rm` က file ကို ဖျက်တဲ့ command ဖြစ်ပါတယ်။ ဒီ path က အခုရေးလိုက်တဲ့ sudo rule file ဖြစ်ပါတယ်။

### directory permission

ရှိပြီးသား directory ကို group အသစ်တစ်ခု ထပ်ပေးတာဖြစ်ပါတယ်။ owner group အဟောင်းကတော့ မပျက်ပါဘူး။ `/path` နေရာမှာ တကယ့် directory ကို ထည့်ပေးပါ။

```bash
setfacl -m g:GROUPNAME:rwx /path
```

`setfacl` က ACL ကို ရေးတဲ့ command ဖြစ်ပါတယ်။ `-m` က entry တစ်ခုကို ပြင်ထည့်တာဖြစ်ပါတယ်။ `g` က user တစ်ယောက်ကို မဟုတ်ဘဲ group ကို ပြောတာဖြစ်ပါတယ်။ `GROUPNAME` က ဘယ် group လဲဆိုတာဖြစ်ပြီး၊ `rwx` က read၊ write၊ directory ထဲဝင်ခွင့်ဖြစ်ပါတယ်။ နောက်က `/path` က ဘယ် directory လဲဆိုတာဖြစ်ပါတယ်။

```bash
setfacl -m d:g:GROUPNAME:rwx /path
```

`d` က default ACL ဖြစ်ပါတယ်။ ဒီ directory ထဲမှာ နောက်မှ ပေါ်လာမယ့် file အသစ်တွေမှာပါ ဒီ group permission ပါလာအောင် လုပ်ပေးတာဖြစ်ပါတယ်။

```bash
getfacl /path   
```

`getfacl` က အဲဒီ directory ရဲ့ ACL ကို ပြပေးပါတယ်။ `group:GROUPNAME:rwx` ပေါ်လာရင် ကပ်ပြီးပါပြီ။

## 4. User ကို group ထဲထည့်ခြင်း

```bash
usermod -aG GROUPNAME NEWUSER
```

`usermod` က ရှိပြီးသား user ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။ `-G` က supplementary group ထည့်မယ်လို့ ပြောတာဖြစ်ပါတယ်။ `-a` က append ဖြစ်ပြီး၊ အရင် group တွေကို မဖြုတ်ဘဲ အသစ်ကို ပေါင်းပေးပါတယ်။ `-a` မပါဘဲ `-G` တစ်ခုတည်း ရိုက်မိရင် အရင် supplementary group တွေ ကျွတ်သွားပါမယ်။

`GROUPNAME` မှာ sudo rule နဲ့ directory ACL ကပ်ပြီးသားဆိုရင် user ဆီကို permission လိုက်ရောက်ပါတယ်။

```bash
id NEWUSER
getent group GROUPNAME
```

`id` ထဲမှာ `GROUPNAME` ပါရပါမယ်။ `getent group` ရဲ့ နောက်ဆုံးကွက်မှာ `NEWUSER` ပါရပါမယ်။

```bash
sudo -l -U NEWUSER
```

`sudo -l` က ဒီ user က ဘယ် command တွေကို run ခွင့်ရှိလဲ ပြပေးပါတယ်။ `-U` က ဘယ် user လဲ ပြောတာဖြစ်ပါတယ်။ group rule ထဲက command တွေ ပေါ်လာရင် role ရောက်ပါပြီ။

SSH နဲ့ ဝင်ထားပြီးသား session မှာ directory permission အသစ်က မပါသေးပါဘူး။ ထွက်ပြီး ပြန်ဝင်မှ directory ဘက်က အလုပ်စလုပ်ပါမယ်။

## 5. User delete

ဖျက်မယ့်လူက ကိုယ်ဆောက်ထားတဲ့ `NEWUSER` ဖြစ်ပါတယ်။ သူ့ primary group ပါ လိုက်ပျက်နိုင်ပါတယ်။ `network-engineers` လို နောက်မှ ထည့်ထားတဲ့ group ကတော့ မပျက်ပါဘူး။

```bash
id NEWUSER
ps -u NEWUSER
```

`ps` က run နေတဲ့ process တွေကို ပြပေးပါတယ်။ `-u` က အဲဒီ user ရဲ့ process တွေကိုပဲ ပြခိုင်းတာဖြစ်ပါတယ်။ ဘာမှမပေါ်ရင် သူ login မလုပ်ထားပါဘူး။ ပေါ်နေရင် SSH ကို အရင်ပိတ်ထားပါ။ login နေတဲ့ user ကို `userdel` က ဖျက်မပေးပါဘူး။

SSH list ထဲ ထည့်ထားရင် နာမည်ကို ဖြုတ်ပါ။ ဒီ note အတိုင်း ထည့်ထားရင် နာမည်က စာကြောင်းအဆုံးမှာ ရှိပါတယ်။ အဆုံးက နာမည်ကိုပဲ ဖြုတ်ပါ။

```bash
sed -i 's/ NEWUSER$//' /etc/ssh/sshd_config.d/10-hardening.conf
```

`sed` က စာကြောင်းကို ရှာပြီး အစားထိုးတဲ့ command ဖြစ်ပါတယ်။ `-i` က file ထဲကို ပြန်ရေးတာဖြစ်ပါတယ်။ `s/အဟောင်း/အသစ်/` မှာ အသစ်က ဗလာဆိုရင် အဟောင်းကို ဖျက်တာဖြစ်ပါတယ်။ space တစ်လုံးနဲ့ `NEWUSER`၊ `$` က စာကြောင်းအဆုံးဖြစ်လို့ အဆုံးက နာမည်ပဲ ပြုတ်သွားပါတယ်။ file က `AllowUsers` ရှိတဲ့ file ဖြစ်ပါတယ်။

```bash
sed -i 's/,NEWUSER$//' /etc/ssh/sshd_config.d/99-key-only-users.conf
```

ဒီတစ်ကြောင်းက `Match` list ထဲက comma နဲ့ နာမည်ကို အဆုံးကနေ ဖျက်တာဖြစ်ပါတယ်။ file က password login ကို ပိတ်ထားတဲ့ SSH file ဖြစ်ပါတယ်။

```bash
sshd -t && systemctl reload sshd
```

`sshd -t` က SSH config ကို service မဖွင့်ဘဲ စစ်တာဖြစ်ပါတယ်။ `&&` က ရှေ့က စစ်ချက်အောင်မှ နောက် command ကို run ခိုင်းတာဖြစ်ပါတယ်။ `systemctl reload sshd` က sshd ကို မပိတ်ဘဲ config အသစ်ကို ဖတ်ခိုင်းပါတယ်။ ဝင်ထားပြီးသား connection က မကျပါဘူး။

```bash
rm -f /root/ssh-keys/NEWUSER /root/ssh-keys/NEWUSER.pub
```

`rm` က file ကို ဖျက်တဲ့ command ဖြစ်ပါတယ်။ `-f` က file မရှိလည်း error နဲ့ မရပ်အောင် လုပ်ပေးတာဖြစ်ပါတယ်။ ပထမ path က private key ဖြစ်ပြီး၊ ဒုတိယ path က public key ဖြစ်ပါတယ်။ home ထဲက key က အောက်က `userdel -r` မှာ home နဲ့အတူ ပါသွားပါမယ်။

```bash
userdel -r NEWUSER
```

`userdel` က `/etc/passwd`၊ `/etc/shadow`၊ `/etc/group` ထဲက ဒီ user ကို ဖျက်ပါတယ်။ supplementary group list ကနေလည်း ဖြုတ်ပေးပါတယ်။ group ကိုယ်တိုင်ကိုတော့ မဖျက်ပါဘူး။ `-r` က `/home/NEWUSER` နဲ့ mail spool ကိုပါ ဖျက်တာဖြစ်ပါတယ်။

နာမည်တူ primary group ကို တခြား user ရဲ့ primary group မဖြစ်တော့မှ လိုက်ဖျက်ပါတယ်။ `-f` က login နေသေးရင်ပါ၊ တခြား user သုံးနေတဲ့ group ပါ ဖျက်နိုင်လို့ ဒီနေရာမှာ မသုံးသင့်ပါဘူး။

```bash
getent passwd NEWUSER
getent group NEWUSER
ls -ld /home/NEWUSER
```

`getent passwd` မှာ ဘာမှမပေါ်ရင် account မရှိတော့ပါဘူး။ `getent group NEWUSER` မှာ ဘာမှမပေါ်ရင် primary group ပါ မရှိတော့ပါဘူး။ `ls -ld` က directory တစ်ခုရဲ့ permission ကို ပြပေးပါတယ်။ `No such file` ပေါ်လာရင် home မရှိတော့ပါဘူး။

user ကို ဖျက်လို့ `/etc/sudoers.d/network-engineers` က မပျက်ပါဘူး။ အဲဒါက group ရဲ့ permission file ဖြစ်ပါတယ်။

## 6. Group delete

ဖျက်မယ့် group က ကိုယ်ဆောက်ထားတဲ့ `GROUPNAME` ဖြစ်ပါတယ်။ user တစ်ယောက်ရဲ့ primary GID အဖြစ် ကျန်နေရင် `groupdel` က မဖျက်ပါဘူး။ အဲဒီ user ကို အရင်ဖျက်ပါ။

```bash
getent group GROUPNAME
```

နောက်ဆုံးကွက်က member list ဖြစ်ပါတယ်။ လူတွေ ပါနေသေးရင် group ကို ဖျက်လိုက်တာနဲ့ သူတို့ဆီက ဒီ permission ပြုတ်သွားပါမယ်။ user account ကတော့ မပျက်ပါဘူး။

group ရဲ့ sudo file ရှိရင် အရင်ဖျက်ပါ။ file name ကို group name အတိုင်း ထားမှ ဒီ command နဲ့ ကိုက်ပါတယ်။

```bash
rm -f /etc/sudoers.d/GROUPNAME
visudo -c
```

`rm -f` က rule file ကို ဖျက်တာဖြစ်ပါတယ်။ file မရှိလည်း ရပ်မနေပါဘူး။ `visudo -c` က ကျန်တဲ့ sudo file အားလုံးကို စစ်ပေးပါတယ်။ `parsed OK` ဖြစ်မှ နောက်ကို ဆက်လုပ်လို့ရပါတယ်။ `network-engineers` ကို ဖျက်မယ်ဆိုရင် path က `/etc/sudoers.d/network-engineers` ဖြစ်ပါတယ်။

directory မှာ ACL တပ်ထားရင် ဖြုတ်ပါ။

```bash
setfacl -x g:GROUPNAME /path
setfacl -x d:g:GROUPNAME /path
```

`-x` က ACL entry ကို ဖြုတ်တာဖြစ်ပါတယ်။ `g:GROUPNAME` က group permission ဖြစ်ပြီး၊ `d:g:GROUPNAME` က file အသစ်အတွက် ထားခဲ့တဲ့ default ဖြစ်ပါတယ်။

```bash
groupdel GROUPNAME
```

`groupdel` က `/etc/group` နဲ့ `/etc/gshadow` ထဲက group ကို ဖျက်တဲ့ command ဖြစ်ပါတယ်။ primary group အဖြစ် user တစ်ယောက်မှာ ကျန်နေရင် မဖျက်ပါဘူး။ user ကို အရင်ဖျက်ပြီးမှ ပြန်ရိုက်ပါ။ `-f` က primary group ဖြစ်နေသေးရင်ပါ ဖျက်နိုင်လို့ မသုံးသင့်ပါဘူး။

```bash
getent group GROUPNAME
```

ဘာမှမပေါ်ရင် group မရှိတော့ပါဘူး။

```bash
find / -group GROUPNAME 2>/dev/null
```

`find` က file ကို ရှာတဲ့ command ဖြစ်ပါတယ်။ `/` က စက်တစ်ခုလုံးကနေ စရှာတာဖြစ်ပါတယ်။ `-group` က အဲဒီ group ပိုင်တဲ့ file တွေကိုပဲ ပြခိုင်းတာဖြစ်ပါတယ်။ `2>` က error message ကို ဘေးကို ပို့တာဖြစ်ပြီး၊ `/dev/null` က ပစ်လိုက်တဲ့ နေရာဖြစ်ပါတယ်။ read permission မရှိတဲ့ directory သတိပေးချက် မပေါ်အောင်ပါ။ group ကို ဖျက်ပြီးသား file တွေက owner group အဟောင်းနဲ့ ကျန်နေနိုင်လို့ ဒီ command နဲ့ လိုက်ကြည့်လို့ရပါတယ်။

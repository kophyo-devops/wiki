# Oracle Linux: User အသစ်ဆောက်ခြင်း

ဒီစက်မှာ user အသစ်တစ်ယောက်ကို password နဲ့ မဝင်ဘဲ SSH key နဲ့ပဲ ဝင်အောင် ဆောက်တဲ့အခါ ဒီ note အတိုင်း လုပ်လို့ရပါတယ်။ `NEWUSER` နေရာတိုင်းမှာ တကယ့် login name ကို ထည့်ပေးပါ။ ရှိပြီးသား user ရဲ့ နာမည်ကို ဥပမာအဖြစ် မသုံးထားပါဘူး။

Group ဆောက်တာ၊ group ဖျက်တာ၊ permission file ကို အသေးစိတ် ပြန်ဖြုတ်တာက `/root/notes/oracle-linux-user-group.md` ထဲမှာ ရှိပါတယ်။ ဒီဖိုင်က user တစ်ယောက်ကို ဝင်လို့ရတဲ့အထိ လုပ်တဲ့ အစဉ်ဖြစ်ပါတယ်။

`root` နဲ့ ရှိပြီးသား system account တွေကို ဒီနည်းနဲ့ မဆောက်ပါနဲ့။ `PermitRootLogin` ကိုလည်း မပြင်ပါနဲ့။

## 1. Role ရွေးခြင်း

အရင်ဆုံး ဒီ user က ဘယ်အလုပ်လုပ်မလဲ ရွေးပါ။ Role အလိုက် နောက်ပိုင်းမှာ ကပ်မယ့် permission က မတူပါဘူး။

| Role | ရမယ့် permission |
|---|---|
| Developer | `developers` group နဲ့ `/opt` ထဲ ရေးခွင့် |
| Developer + tools | အပေါ်ကအတိုင်း၊ ပြီးရင် `npm`၊ `npx`၊ `docker`၊ `podman` |
| Admin | system တစ်ခုလုံး၊ kernel နဲ့ root shell မပါ |
| Network engineer | `nmcli`၊ `firewall-cmd`၊ `tcpdump`၊ `ip`၊ `NetworkManager` နဲ့ `firewalld` |

Network engineer ဆိုရင် sudo rule က group file မှာ ရှိပြီးသား ဖြစ်အောင် `/root/notes/oracle-linux-user-group.md` အပိုင်း 3 အတိုင်း အရင်လုပ်ပါ။ ဒီဖိုင်ထဲက အဆင့် 5 မှာ group ထဲ ထည့်ရုံပါ။

## 2. Account ဆောက်ပြီး password lock လုပ်ခြင်း

```bash
useradd -m -s /bin/bash NEWUSER
```

`useradd` က user အသစ်တစ်ယောက် ဖွင့်ပေးတဲ့ command ဖြစ်ပါတယ်။ `/etc/passwd` နဲ့ `/etc/shadow` ထဲကို ရောက်သွားပါတယ်။ နာမည်တူ primary group ကိုလည်း တစ်ခါတည်း ဆောက်ပေးပါတယ်။

`-m` က home directory ကိုပါ ဆောက်ခိုင်းတာဖြစ်ပြီး၊ နေရာက `/home/NEWUSER` ဖြစ်ပါတယ်။ `-s` က login ဝင်လာရင် သုံးမယ့် shell ကို ပြောတာဖြစ်ပါတယ်။ နောက်က `/bin/bash` က အဲဒီ shell ဖြစ်ပါတယ်။ `NEWUSER` နေရာမှာ တကယ့် login name ကို ထည့်ပေးပါ။

```bash
passwd -l NEWUSER
```

`passwd` က password ကို ကိုင်တွယ်တဲ့ command ဖြစ်ပါတယ်။ `-l` က lock လုပ်တာဖြစ်ပြီး၊ `/etc/shadow` ထဲက hash ရှေ့မှာ `!` တက်သွားပါတယ်။ အဲဒီအခါ password နဲ့ login ဝင်လို့ မရတော့ပါဘူး။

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
chage -l NEWUSER
```

`id` က UID၊ primary GID၊ ပါနေတဲ့ group တွေကို ပြပေးပါတယ်။ `passwd -S` မှာ `LK` ပေါ်လာရင် password lock ဖြစ်နေပါပြီ။ `chage -l` မှာ Password expires နဲ့ Account expires က `never` ဖြစ်ရပါမယ်။

## 3. SSH key တပ်ခြင်း

```bash
install -d -m 700 /root/ssh-keys
```

`install` က directory ဆောက်တာနဲ့ file ကူးတာကို permission နဲ့ owner တစ်ခါတည်း တပ်လို့ရတဲ့ command ဖြစ်ပါတယ်။ `-d` က directory ဆောက်တာဖြစ်ပါတယ်။ `-m 700` က owner တစ်ယောက်တည်း read၊ write၊ directory ထဲ ဝင်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။ `/root/ssh-keys` က private key ထားမယ့် directory ဖြစ်ပါတယ်။

```bash
ssh-keygen -t ed25519 -f /root/ssh-keys/NEWUSER -N "" -C "NEWUSER@host"
```

`ssh-keygen` က key စုံဆောက်ပေးပါတယ်။ Private key တစ်ဖိုင်နဲ့ `.pub` တစ်ဖိုင် ထွက်လာပါတယ်။

`-t` က key အမျိုးအစားကို ပြောတာဖြစ်ပြီး၊ `ed25519` က သုံးမယ့်ပုံစံဖြစ်ပါတယ်။ `-f` က private key သိမ်းမယ့် path ဖြစ်ပါတယ်။ Public key က အဲဒီ path နောက်မှာ `.pub` တပ်ပြီး သိမ်းပါတယ်။ `-N` က key file ကို ဖွင့်ဖို့ passphrase ဖြစ်ပြီး၊ `""` က ဗလာဖြစ်လို့ passphrase မတောင်းပါဘူး။ `-C` က public key စာကြောင်းအဆုံးမှာ ထည့်မယ့် comment ဖြစ်ပါတယ်။ ဝင်ခွင့်ကို မပြောင်းပါဘူး။ ဘယ်သူ့ key လဲ မှတ်ဖို့ပါ။

```bash
chmod 600 /root/ssh-keys/NEWUSER
chmod 644 /root/ssh-keys/NEWUSER.pub
```

ပထမ command က private key ကို owner တစ်ယောက်တည်း read/write လုပ်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။ `600` မဖြစ်ရင် SSH က key ကို လက်မခံပါဘူး။ ဒုတိယ command က public key ကို owner က read/write လုပ်လို့ရပြီး၊ group နဲ့ others က read လုပ်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။ ဝင်ဖို့ သုံးတာက `.pub` မဟုတ်တဲ့ file ဖြစ်ပါတယ်။

```bash
install -d -m 700 -o NEWUSER -g NEWUSER /home/NEWUSER/.ssh
```

`-d` က `/home/NEWUSER/.ssh` directory ကို ဆောက်တာဖြစ်ပါတယ်။ `-m 700` က owner တစ်ယောက်တည်း ဝင်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။ `-o` က owner ကို ပေးတာဖြစ်ပြီး၊ `-g` က group ကို ပေးတာဖြစ်ပါတယ်။ နှစ်ခုလုံး `NEWUSER` ဖြစ်ရပါမယ်။ owner က `root` ဖြစ်နေရင် SSH က အထဲက key ကို လက်မခံပါဘူး။

```bash
install -m 600 -o NEWUSER -g NEWUSER /root/ssh-keys/NEWUSER.pub /home/NEWUSER/.ssh/authorized_keys
```

ဒီ command က public key ကို `authorized_keys` ဆိုတဲ့ နာမည်နဲ့ ကူးတာဖြစ်ပါတယ်။ `-m 600` က owner တစ်ယောက်တည်း read/write လုပ်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။ `-o` နဲ့ `-g` က file ရဲ့ owner နဲ့ group ကို `NEWUSER` လုပ်ပေးပါတယ်။ ပထမ path က ကူးမယ့် public key ဖြစ်ပြီး၊ ဒုတိယ path က SSH က ဝင်ခွင့်စစ်ဖို့ ဖတ်တဲ့ file ဖြစ်ပါတယ်။

```bash
restorecon -Rv /home/NEWUSER/.ssh
```

`restorecon` က SELinux context ကို ဒီ file မျိုးအတွက် ထားရမယ့် default အတိုင်း ပြန်တပ်ပေးပါတယ်။ `-R` က directory ထဲက file တွေကိုပါ လုပ်တာဖြစ်ပြီး၊ `-v` က ဘာပြောင်းသွားလဲ ပြခိုင်းတာဖြစ်ပါတယ်။ context မှားနေရင် key မှန်လည်း ဝင်လို့မရပါဘူး။

## 4. SSH list ထဲထည့်ခြင်း

`/etc/ssh/sshd_config.d/10-hardening.conf` ထဲက `AllowUsers` စာကြောင်းအဆုံးမှာ နာမည်အသစ်ကို ထည့်ပါ။ ရှိပြီးသား နာမည်တွေကို မဖြုတ်ပါနဲ့။ `NEWUSER` ကို တကယ့်နာမည်နဲ့ လဲပြီးမှ ရိုက်ပါ။ တစ်ခါပဲ ရိုက်ပါ။

```bash
sed -i 's/^AllowUsers.*/& NEWUSER/' /etc/ssh/sshd_config.d/10-hardening.conf
```

`sed` က စာကြောင်းကို ရှာပြီး အစားထိုးတဲ့ command ဖြစ်ပါတယ်။ `-i` က file ထဲကို ပြန်ရေးတာဖြစ်ပါတယ်။ `s/အဟောင်း/အသစ်/` က အစားထိုးပုံစံဖြစ်ပါတယ်။ `^AllowUsers` က စာကြောင်းအစက `AllowUsers` ဖြစ်တဲ့ကြောင်းကို ရှာတာဖြစ်ပြီး၊ `.*` က အဲဒီနောက်က စာလုံးအားလုံးဖြစ်ပါတယ်။ `&` က ရှာတွေ့တဲ့ စာကြောင်းအဟောင်းကို အတိုင်းထားတာဖြစ်ပါတယ်။ နောက်က `NEWUSER` က အဆုံးမှာ ထပ်ထည့်တာဖြစ်ပါတယ်။

ဒီ list ထဲ မပါရင် key မှန်လည်း ဝင်လို့မရပါဘူး။

`/etc/ssh/sshd_config.d/99-key-only-users.conf` ထဲက `Match` စာကြောင်းကိုလည်း ဒီအတိုင်း လုပ်ပါ။

```bash
sed -i 's/^Match User.*/&,NEWUSER/' /etc/ssh/sshd_config.d/99-key-only-users.conf
```

`Match User` က နောက်က user တွေအတွက်ပဲ အောက်က SSH rule ကို သုံးပါလို့ ပြောတာဖြစ်ပါတယ်။ `&` က စာကြောင်းအဟောင်းကို ထားပြီး၊ comma နဲ့ နာမည်အသစ်ကို အဆုံးမှာ ထည့်တာဖြစ်ပါတယ်။ ဒီ list ထဲက user ကို SSH က password မတောင်းပါဘူး။ password ကို lock ထားလို့ တောင်းရင် ရိုက်လို့မရပါဘူး။

```bash
chmod 600 /etc/ssh/sshd_config.d/10-hardening.conf /etc/ssh/sshd_config.d/99-key-only-users.conf
```

`chmod 600` က file နှစ်ဖိုင်လုံးကို owner တစ်ယောက်တည်း read/write လုပ်လို့ရအောင် လုပ်တာဖြစ်ပါတယ်။

```bash
restorecon -v /etc/ssh/sshd_config.d/10-hardening.conf /etc/ssh/sshd_config.d/99-key-only-users.conf
```

SSH file နှစ်ဖိုင်ရဲ့ SELinux context ကို default အတိုင်း ပြန်တပ်ပေးပါတယ်။ `-v` က ဘာပြောင်းသွားလဲ ပြခိုင်းတာဖြစ်ပါတယ်။

```bash
sshd -t && systemctl reload sshd
```

`sshd -t` က SSH config ကို service မဖွင့်ဘဲ စစ်တာဖြစ်ပါတယ်။ `&&` က ရှေ့က စစ်ချက်အောင်မှ နောက် command ကို run ခိုင်းတာဖြစ်ပါတယ်။ `systemctl reload sshd` က sshd ကို မပိတ်ဘဲ config အသစ်ကို ဖတ်ခိုင်းပါတယ်။ ဝင်ထားပြီးသား connection က မကျပါဘူး။ `sshd -t` မအောင်ရင် reload မဖြစ်ပါဘူး။

## 5. Role အလိုက် permission ကပ်ခြင်း

### Developer

`/opt` ကို ရေးခွင့်က `developers` group မှာ ရှိပြီးသားဖြစ်ပါတယ်။ User ကို အဲဒီ group ထဲ ထည့်လိုက်ရင် ရေးခွင့်ရပါမယ်။

```bash
usermod -aG developers NEWUSER
```

`usermod` က ရှိပြီးသား user ကို ပြင်တဲ့ command ဖြစ်ပါတယ်။ `-G` က supplementary group ထည့်မယ်လို့ ပြောတာဖြစ်ပါတယ်။ `-a` က append ဖြစ်ပြီး၊ အရင် group တွေကို မဖြုတ်ဘဲ အသစ်ကို ပေါင်းပေးပါတယ်။ `-a` မပါဘဲ `-G` တစ်ခုတည်း ရိုက်မိရင် အရင် supplementary group တွေ ကျွတ်သွားပါမယ်။

ဒီစက်က `/opt` မှာ user တစ်ယောက်ချင်း ACL လည်း တပ်ထားပါတယ်။ အဲဒီပုံစံအတိုင်း ထပ်တပ်ပါ။

```bash
setfacl -m u:NEWUSER:rwx -m d:u:NEWUSER:rwx /opt
```

`setfacl` က ACL ကို ရေးတဲ့ command ဖြစ်ပါတယ်။ `-m` က entry တစ်ခုကို ပြင်ထည့်တာဖြစ်ပါတယ်။ `u:NEWUSER:rwx` က ဒီ user ကို read၊ write၊ directory ထဲဝင်ခွင့် ပေးတာဖြစ်ပါတယ်။ `d:` က default ACL ဖြစ်ပြီး၊ `/opt` ထဲမှာ နောက်မှ ပေါ်လာမယ့် file အသစ်တွေမှာပါ ဒီ permission ပါလာအောင် လုပ်ပေးတာဖြစ်ပါတယ်။

```bash
id NEWUSER
```

`id` ထဲမှာ `developers` ပါရပါမယ်။

### Developer + tools

Developer အဆင့်ကို အရင်လုပ်ပါ။ ပြီးမှ `npm`၊ `npx`၊ `docker`၊ `podman` အတွက် sudo file တစ်ဖိုင် ဆောက်ပါ။

```bash
cat > /etc/sudoers.d/NEWUSER-dev << 'EOF'
NEWUSER ALL=(root) NOPASSWD: /usr/bin/npm, /usr/bin/npx, /usr/bin/docker, /usr/bin/podman
EOF
```

`cat` က ပေးလိုက်တဲ့ စာကို ထုတ်ပေးပါတယ်။ `>` က အဲဒီစာကို file ထဲ ရေးပေးပါတယ်။ `<< 'EOF'` က `EOF` တစ်ကြောင်းတည်း တွေ့မှ ရပ်အောင် နောက်က စာကြောင်းတွေကို file ထဲ ထည့်တာဖြစ်ပါတယ်။ quote ထားလို့ `$` ကို shell က မဖွင့်ပါဘူး။

`NEWUSER` က permission ရမယ့် user ဖြစ်ပါတယ်။ `ALL` က ဒီ file ကို ဖတ်တဲ့ စက်တိုင်းမှာ rule ကို သုံးမယ်လို့ ပြောတာဖြစ်ပါတယ်။ `=(root)` က command ကို root အနေနဲ့ run ခွင့်ပေးတာဖြစ်ပါတယ်။ `NOPASSWD:` က password မတောင်းပါဘူး။ နောက်က path လေးခုက run လို့ရမယ့် command ဖြစ်ပါတယ်။

```bash
chmod 440 /etc/sudoers.d/NEWUSER-dev
restorecon -v /etc/sudoers.d/NEWUSER-dev
visudo -cf /etc/sudoers.d/NEWUSER-dev
visudo -c
```

`chmod 440` က owner နဲ့ group က read လုပ်လို့ရပြီး write မပါအောင် လုပ်တာဖြစ်ပါတယ်။ sudo က write လုပ်လို့ရနေတဲ့ file ကို လက်မခံပါဘူး။ `restorecon -v` က SELinux context ကို ပြန်တပ်ပြီး ဘာပြောင်းသွားလဲ ပြပေးပါတယ်။ `visudo -cf` က ဒီ file တစ်ဖိုင်တည်းကို စစ်တာဖြစ်ပြီး၊ `visudo -c` က sudo file အားလုံးကို စစ်တာဖြစ်ပါတယ်။ `parsed OK` မပေါ်ရင် `rm /etc/sudoers.d/NEWUSER-dev` နဲ့ ဖျက်ပြီး ပြန်ရေးပါ။

### Admin

Admin file အသစ် မဆောက်ပါနဲ့။ `KERNEL` နဲ့ `ROOTSHELL` ဆိုတဲ့ alias ပါပြီးသား file ကို `/etc/sudoers.d/` ထဲမှာ ရှာပါ။ ဒုတိယ file မှာ နာမည်ထပ်ရင် `visudo` က ပယ်ပါတယ်။ ရှာတွေ့တဲ့ file အောက်ဆုံးမှာ စာကြောင်းတစ်ကြောင်းပဲ ထည့်ပါ။ `ADMIN_FILE` နေရာမှာ အဲဒီ file ရဲ့ နာမည်ကို ထည့်ပေးပါ။

```text
NEWUSER ALL=(ALL) NOPASSWD: ALL, !KERNEL, !ROOTSHELL
```

`ALL=(ALL)` က command ကို root အပါအဝင် ဘယ် user အနေနဲ့မဆို run လို့ရတယ်လို့ ပြောတာဖြစ်ပါတယ်။ `NOPASSWD:` က password မတောင်းပါဘူး။ `ALL` က command အားလုံးဖြစ်ပြီး၊ `!KERNEL` နဲ့ `!ROOTSHELL` က အဲဒီစာရင်းထဲက command တွေကို ထုတ်ထားတာဖြစ်ပါတယ်။ `sudo bash`၊ `sudo su` လို root shell က ဒီစာရင်းထဲမှာ မပါပါဘူး။

```bash
visudo -cf /etc/sudoers.d/ADMIN_FILE
visudo -c
```

`parsed OK` မပေါ်ရင် ထည့်လိုက်တဲ့ စာကြောင်းကို ပြန်ဖြုတ်ပါ။

### Network engineer

```bash
usermod -aG network-engineers NEWUSER
```

`-aG` က အရင် group တွေကို မဖြုတ်ဘဲ `network-engineers` ထဲကို ထည့်ပေးတာဖြစ်ပါတယ်။ sudo rule က အဲဒီ group ပေါ်မှာ ကပ်ပြီးသားဖြစ်မှ command တွေ ရပါမယ်။

## 6. ဝင်လို့ရမရ စစ်ခြင်း

```bash
ssh -i /root/ssh-keys/NEWUSER -o IdentitiesOnly=yes -o BatchMode=yes NEWUSER@127.0.0.1 'id'
```

`ssh` က အဝေးက စက်ထဲ ဝင်တဲ့ command ဖြစ်ပြီး၊ ဒီနေရာမှာ ကိုယ့်စက်ကိုပဲ ပြန်ဝင်ပြီး စစ်တာဖြစ်ပါတယ်။ `-i` က သုံးမယ့် private key path ဖြစ်ပါတယ်။ `-o` က SSH option တစ်ခုကို နောက်က စာသားမှာ ပေးတာဖြစ်ပါတယ်။ `IdentitiesOnly=yes` က ဒီ `-i` key တစ်ခုတည်းကို စမ်းခိုင်းတာဖြစ်ပါတယ်။ `BatchMode=yes` က password မေးတဲ့ မျက်နှာပြင်ကို မဖွင့်ပါဘူး။ `NEWUSER@127.0.0.1` က ဘယ် user နဲ့ ဘယ်စက်ထဲ ဝင်မလဲဖြစ်ပြီး၊ `127.0.0.1` က ကိုယ့်စက်ဖြစ်ပါတယ်။ `'id'` က ဝင်ပြီးရင် run မယ့် command ဖြစ်ပါတယ်။ `uid` ပေါ်လာရင် key နဲ့ ဝင်လို့ရပါပြီ။

```bash
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no -o BatchMode=yes NEWUSER@127.0.0.1 true
```

`PreferredAuthentications=password` က password နဲ့ပဲ စမ်းခိုင်းတာဖြစ်ပါတယ်။ `PubkeyAuthentication=no` က key ကို မသုံးပါဘူး။ `true` က ဝင်ပြီးရင် အောင်တဲ့ command အလွတ်ကို run ခိုင်းတာဖြစ်ပါတယ်။ `Permission denied (publickey)` ပေါ်လာရင် password နဲ့ မဝင်ရပါဘူး။ ဒါက မျှော်ထားတဲ့ ရလဒ်ဖြစ်ပါတယ်။

Developer ဆိုရင် `/opt` ကိုပါ စမ်းပါ။

```bash
su -s /bin/bash NEWUSER -c 'touch /opt/NEWUSER-write-test && rm /opt/NEWUSER-write-test'
```

`su` က နောက်က user အနေနဲ့ command run ခိုင်းတာဖြစ်ပါတယ်။ `-s /bin/bash` က သုံးမယ့် shell ကို ပြောတာဖြစ်ပါတယ်။ `-c` က ဝင်ပြီး run မယ့် command ကို quote ထဲမှာ ပေးတာဖြစ်ပါတယ်။ `touch` က file အလွတ်တစ်ဖိုင် ဆောက်တာဖြစ်ပြီး၊ `&&` က အဲဒါအောင်မှ `rm` နဲ့ ပြန်ဖျက်တာဖြစ်ပါတယ်။ error မပေါ်ရင် `/opt` ကို ရေးလို့ရပါပြီ။

Developer + tools ဆိုရင် sudo ကိုပါ စမ်းပါ။

```bash
su -s /bin/bash NEWUSER -c 'sudo -n npm --version'
```

`sudo -n` က password မမေးပါဘူး။ မေးရမယ့်အခြေအနေဆိုရင် ချက်ချင်း ရပ်ပါတယ်။ version နံပါတ်ပေါ်လာရင် `npm` ခွင့်ရောက်ပါပြီ။

```bash
sudo -l -U NEWUSER
```

`sudo -l` က ဒီ user က ဘယ် command တွေ run ခွင့်ရှိလဲ ပြပေးပါတယ်။ `-U` က ဘယ် user လဲ ပြောတာဖြစ်ပါတယ်။

## 7. Key ကို user အားပေးခြင်း

သူ့ကွန်ပျူတာမှာ ရိုက်ပါ။

```bash
scp root@SERVER:/root/ssh-keys/NEWUSER ./NEWUSER
```

`scp` က SSH ပေါ်ကနေ file ကူးတဲ့ command ဖြစ်ပါတယ်။ `SERVER` နေရာမှာ စက်ရဲ့ address ကို ထည့်ပေးပါ။ `root@SERVER` က file ယူမယ့် စက်နဲ့ user ဖြစ်ပါတယ်။ `:` နောက်က path က စက်ပေါ်က private key ဖြစ်ပါတယ်။ `./NEWUSER` က သူ့ကွန်ပျူတာမှာ သိမ်းမယ့် file name ဖြစ်ပြီး၊ `.` က အခုရောက်နေတဲ့ directory ဖြစ်ပါတယ်။

```bash
chmod 600 ./NEWUSER
```

သူ့ကွန်ပျူတာမှာလည်း private key က owner တစ်ယောက်တည်း read/write လုပ်လို့ရရပါမယ်။ `600` မဖြစ်ရင် SSH က key ကို လွှင့်ပြီး password ပြန်တောင်းပါမယ်။ ဒီစက်က password ကို lock ထားလို့ အဲဒီအချိန်မှာ `Permission denied (publickey)` ပဲ ပြပါမယ်။

```bash
ssh -i ./NEWUSER NEWUSER@SERVER
```

`-i ./NEWUSER` က အခုကူးထားတဲ့ private key နဲ့ ဝင်တာဖြစ်ပါတယ်။ `NEWUSER@SERVER` က user အသစ်နဲ့ ဒီစက်ထဲ ဝင်တာဖြစ်ပါတယ်။ shell ပေါ်လာရင် ဝင်လို့ရပါပြီ။

# Oracle Linux: User အသစ်ဆောက်ခြင်း
`pos-sandbox` မှာ user အသစ်တစ်ယောက်ကို password နဲ့ မဝင်ဘဲ SSH key နဲ့ပဲ ဝင်အောင် ဆောက်တဲ့အခါ ဒီ note အတိုင်း လုပ်လို့ရပါတယ်။ `NEWUSER` နေရာတိုင်းမှာ တကယ့် login name ကို ထည့်ပေးပါ။
Group ဆောက်တာ၊ group ဖျက်တာ၊ permission file ကို အသေးစိတ် ပြန်ဖြုတ်တာက `/root/notes/oracle-linux-user-group.md` ထဲမှာ ရှိပါတယ်။ ဒီဖိုင်က user တစ်ယောက်ကို ဝင်လို့ရတဲ့အထိ လုပ်တဲ့ အစဉ်ဖြစ်ပါတယ်။
`root` နဲ့ `operations` ကို ဒီနည်းနဲ့ မဆောက်ပါနဲ့။ `PermitRootLogin` ကိုလည်း မပြင်ပါနဲ့။
## 1. Role ရွေးခြင်း
အရင်ဆုံး ဒီ user က ဘယ်အလုပ်လုပ်မလဲ ရွေးပါ။ Role အလိုက် နောက်ပိုင်းမှာ ကပ်မယ့် permission က မတူပါဘူး။
| Role | ဘယ်သူလိုလဲ | ရမယ့် permission |
|---|---|---|
| Developer | `jsc-user`၊ `thawzinoo` | `developers` group နဲ့ `/opt` ထဲ ရေးခွင့် |
| Developer + tools | `aungkooo` | အပေါ်ကအတိုင်း၊ ပြီးရင် `npm`၊ `npx`၊ `docker`၊ `podman` |
| Admin | `htoomyat` | system တစ်ခုလုံး၊ kernel နဲ့ root shell မပါ |
| Network engineer | `network-engineers` | `nmcli`၊ `firewall-cmd`၊ `tcpdump`၊ `ip`၊ `NetworkManager` နဲ့ `firewalld` |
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
ssh-keygen -t ed25519 -f /root/ssh-keys/NEWUSER -N "" -C "NEWUSER@pos-sandbox"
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
`/etc/ssh/sshd_config.d/10-hardening.conf` ထဲက `AllowUsers` တစ်ကြောင်းကို ဒီအတိုင်း ဖြစ်အောင် လုပ်ပါ။ `NEWUSER` ကို တကယ့်နာမည်နဲ့ လဲပြီးမှ ရိုက်ပါ။ တစ်ခါပဲ ရိုက်ပါ။
```bash
sed -i 's/^AllowUsers .*/AllowUsers root operations aungkooo htoomyat jsc-user thawzinoo NEWUSER/' /etc/ssh/sshd_config.d/10-hardening.conf
```
`sed` က စာကြောင်းကို ရှာပြီး အစားထိုးတဲ့ command ဖြစ်ပါတယ်။ `-i` က file ထဲကို ပြန်ရေးတာဖြစ်ပါတယ်။ `s/အဟောင်း/အသစ်/` က အစားထိုးပုံစံဖြစ်ပါတယ်။ `^AllowUsers` က စာကြောင်းအစက `AllowUsers` ဖြစ်တဲ့ကြောင်းကို ရှာတာဖြစ်ပြီး၊ `.*` က အဲဒီနောက်က စာလုံးအားလုံးဖြစ်ပါတယ်။ ဒါကြောင့် စာကြောင်းတစ်ကြောင်းလုံးကို အသစ်နဲ့ လဲတာဖြစ်ပါတယ်။
ဒီ list ထဲ မပါရင် key မှန်လည်း ဝင်လို့မရပါဘူး။ အဟောင်းစာရင်းကို ထိန်းပြီး နာမည်အသစ်ကို အဆုံးမှာ ထည့်ထားတာဖြစ်ပါတယ်။
`/etc/ssh/sshd_config.d/99-key-only-users.conf` ထဲက `Match` တစ်ကြောင်းကိုလည်း ဒီအတိုင်း လုပ်ပါ။
```bash
sed -i 's/^Match User .*/Match User aungkooo,htoomyat,jsc-user,thawzinoo,NEWUSER/' /etc/ssh/sshd_config.d/99-key-only-users.conf
```
`Match User` က နောက်က user တွေအတွက်ပဲ အောက်က SSH rule ကို သုံးပါလို့ ပြောတာဖြစ်ပါတယ်။ လူနာမည်ကြားက comma က user တစ်ယောက်နဲ့ နောက်တစ်ယောက်ကို ခွဲတာဖြစ်ပါတယ်။ ဒီ list ထဲက user ကို SSH က password မတောင်းပါဘူး။ password ကို lock ထားလို့ တောင်းရင် ရိုက်လို့မရပါဘူး။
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
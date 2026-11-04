# Chrony Server Configuration

Configuration မပြုလုပ်ခင် အရင်ဆုံး မူလ origin file အား backup ပြုလုပ်ပေးပါ။

```command
sudo cp /etc/chrony/chrony.conf /etc/chrony/chrony.conf.bak
```

Config file ကို ဖွင့်ပါ။
```command
sudo nano /etc/chrony/chrony.conf
```
Ubuntu မှာ default upstream server တွေရှိနိုင်ပါတယ်။

ဥပမာ - 

> pool ntp.ubuntu.com iburst maxsources 4 </br>
pool 0.ubuntu.pool.ntp.org iburst maxsources 1</br>
pool 1.ubuntu.pool.ntp.org iburst maxsources 1</br>
>

ဒါတွေကိုသုံးလို့ရပါတယ်။

ပြီးရင် အရေးကြီးတာက client subnet ကို allow ပေးရပါမယ်။

ဥပမာ DB / Server network က:

> 10.2.12.0/27
>

ဆိုရင်

```conf
allow 10.2.12.0/27
```

Example configuration:
``` conf
pool ntp.ubuntu.com iburst maxsources 4

allow 10.2.12.0/27

makestep 1.0 3
rtcsync
```

## Internet မရှိတဲ့ internal network ဆိုရင်

NTP server ကို internal clock source အဖြစ် fallback သုံးချင်ရင် -

```conf
local stratum 10
```

Example: 

```conf
allow 10.2.12.0/27

local stratum 10

makestep 1.0 3
rtcsync
```

ဒါပေမယ့် Internet ရှိရင် pool upstream သုံးတာပိုကောင်းပါတယ်။
[ <- Back to Menu](../Readme.md)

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

## Chrony Server Restart

Config ပြီးရင် -

```command
sudo systemctl restart chrony
sudo systemctl enable chrony
sudo systemctl status chrony
```
## Server ဘက် NTP Source စစ်ခြင်း

```command
chronyc sources -v
```

Example:

>MS Name/IP address         Stratum Poll Reach LastRx Last sample </br>
===============================================================================</br>
^* ntp-server.example.com        2   6   377    23   -123us[ -145us] +/- 12ms</br>
>

^* ဆိုတာ လက်ရှိ synchronize လုပ်နေတဲ့ source ဖြစ်ပါတယ်။

နောက် တစ်ခု -

```command
chronyc tracking
```

Example: 
>Reference ID    : 12345678</br>
Stratum         : 3</br>
Ref time (UTC)  : ...</br>
System time     : 0.000123 seconds fast of NTP time</br>
Last offset     : ...</br>
Leap status     : Normal</br>
>

အရေးကြီးဆုံးက - 

> Leap status : Normal
>

ဖြစ်သင့်ပါတယ်။

## Firewall မှာ NTP Port ကို ဖွင့်ထားပေးရပါမယ်။

NTP က -
>UDP 123
>
ကို သုံးပါတယ်။

ubuntu မှာ မှာ ntp အတွက် UDP port 123 ကို ဖွင့်ပေးရန် - 

```command
sudo ufw allow from 10.2.12.0/27 to any port 123 proto udp
```

Server က port 123 listen လုပ် / မလုပ် စစ်ရန်။

```command
sudo ss -ulpn | grep :123
```

[ NTP Client Installation ](../client/installation.md)
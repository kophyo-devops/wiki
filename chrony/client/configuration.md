[ <- Back to NTP Menu](../Readme.md)

# Chrony Client Configuration

Example NTP Server IP -

>10.2.12.11
>

Client မှာ config backup အား အောက်ပါ command ဖြင့် ပြုလုပ်ပါ - 

```command
sudo cp /etc/chrony/chrony.conf /etc/chrony/chrony.conf.bak
```

```command
sudo nano /etc/chrony/chrony.conf
```

Default ဖြစ်တဲ့ 

> pool ntp.ubuntu.com ...

တွေကို comment လုပ်သွားပါ။

```command
# pool ntp.ubuntu.com iburst maxsources 4
# pool 0.ubuntu.pool.ntp.org iburst maxsources 1
# pool 1.ubuntu.pool.ntp.org iburst maxsources 1
```

ပြီးရင် internal NTP server ထည့်ပါ။

```command
server 10.2.12.11 iburst prefer
```

Example complete client config -

```command
server 10.2.12.11 iburst prefer

makestep 1.0 3

rtcsync
```

## Client Chrony Restart

```command
sudo systemctl restart chrony
```

Status -

```command
sudo systemctl status chrony
```

## Client → Server Connectivity Test

Client ကနေ NTP server ping -

```command
ping 10.2.12.11
```

ပြီးရင် Chrony source စစ်ပါ။

```command
chronyc sources -v
```

Connection successfull ဖြစ်ရင် - 

> MS Name/IP address     Stratum Poll Reach LastRx Last sample</br>
===============================================================================</br>
^* 10.2.12.11                3   6   377    10   -120us[-140us] +/- 15ms</br>
>

အရေးကြီးတာက -

> ^* 10.2.12.11
>

ဆိုရင် client က 10.2.12.11 ကို active NTP source အဖြစ် အသုံးပြုနေပြီ ဖြစ်ပါတယ်။

## Client Tracking စစ်ဆေးခြင်း

```command
chronyc tracking
```

အဓိက ကြည့်ရမည့် value် -

> Reference ID</br>
Stratum</br>
System time</br>
Last offset</br>
Leap status</br>
>

Example -

> Reference ID    : 0A020C0B</br>
Stratum         : 4</br>
System time     : 0.000001 seconds slow of NTP time</br>
Leap status     : Normal</br>
>

Leap status : Normal ဖြစ်ရပါမယ်။

## Synchronization ကို force လုပ်ခြင်း

Time က အရမ်းကွာနေပါက

```command
sudo chronyc makestep
```

ပြီးမှ - 

```command
chronyc tracking
```

စစ်ဆေးပါ။


## timedatectl နဲ့ Final Verification

```command
timedatectl
```

Example -

>Local time: Wed 2026-11-04 11:10:00 +0630</br>
Universal time: Wed 2026-11-04 04:40:00 UTC</br>
RTC time: Wed 2026-11-04 04:40:00</br>
Time zone: Asia/Yangon (+0630, +0630)</br>
System clock synchronized: yes</br>
NTP service: active</br>
RTC in local TZ: no</br>
>

အဓိက က - 

> System clock synchronized: yes</br>
NTP service: active</br>
>

ဖြစ်ရပါမယ်။

## NTP Server ၂ လုံးထားချင်ရင်

Production environment မှာ NTP Server တစ်လုံးတည်းထက် ၂ လုံးထားတာ ပိုကောင်းပါတယ်။

Example - 

> NTP-01 = 10.2.12.11</br>
NTP-02 = 10.2.12.12</br>
>

Client config -

```command
server 10.2.12.11 iburst prefer
server 10.2.12.12 iburst

makestep 1.0 3
rtcsync

```

prefer ပါတဲ့ 10.2.12.11 ကို primary အဖြစ်ဦးစားပေးပါမယ်။ Primary မရတော့ရင် 10.2.12.12 ကိုပြောင်းသုံးနိုင်ပါတယ်။


Production Servers များ အတွက်

coobs-db-01, coobs-db-02, coobs-db-03 မှာ ဒီလိုထားနိုင်ပါတယ်။

```command
server 10.2.12.11 iburst prefer
server 10.2.12.12 iburst

makestep 1.0 3
rtcsync
```

ပြီးရင် -

```command
sudo systemctl restart chrony

chronyc sources -v

chronyc tracking

timedatectl
```

Final healthy state ကတော့ အကြမ်းဖျင်း -

> chronyc sources -v </br>
------------------</br>
^* 10.2.12.11</br>
^+ 10.2.12.12</br>
chronyc tracking</br>
----------------</br>
Leap status : Normal</br>
timedatectl</br>
-------------</br>
Time zone: Asia/Yangon</br>
System clock synchronized: yes</br>
NTP service: active</br>
>

ဒီ state ရပြီဆိုရင် Chrony NTP Server → Client synchronization က မှန်ကန်စွာ အလုပ်လုပ်နေပြီ လို့ယူဆလို့ရပါတယ်။
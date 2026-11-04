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


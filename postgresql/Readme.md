# PostgreSQL 17 + Patroni 3-Node Installation & Configuration

- [PostgreSQL 17 + Patroni 3-Node Installation \& Configuration](#postgresql-17--patroni-3-node-installation--configuration)
  - [1. Hostname verify](#1-hostname-verify)
  - [2. NTP / Time synchronization verify](#2-ntp--time-synchronization-verify)
  - [3. Host resolution](#3-host-resolution)
  - [4. PostgreSQL PGDG Repository](#4-postgresql-pgdg-repository)

## 1. Hostname verify
အောက်က command တွေကို DB01, DB02, DB03 သုံးလုံးလုံး မှာလုပ်ပါမယ် -

Hostname verify

```bash
hostname verify
```

DB1 မှာ - 

```bash
coobs-db-01
10.2.12.8/27
```

DB2 မှာ - 

```bash
coobs-db-02
10.2.12.9/27
```

DB3 မှာ - 

```bash
coobs-db-03
10.2.12.10/27
```

Host name မှန်ကန်လို့ ပါတယ်။ အကယ်၍ မမှန်လျှင် -
DB1 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-01
```
DB2 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-02
```
DB3 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-03
```
အဲ့လို ပြင်ပါ။

## 2. NTP / Time synchronization verify

Database replication ဆိုတာ data တွေကို အချိန်နှင့် တပြေးညီ replica server တွေထံ data တွေ backup သိမ်းတဲ့ process ကို လုပ်တာ ဖြစ်တဲ့ အတွက် vm တစ်လုံးနှင့် တစ်လုံးရဲ့ အချိန်တွေဟာ တူညီနေဖို့ လိုပါမယ် အဲ့အတွက် ntp server ကို infra တိုင်းမှာ သုံးကြပါတယ်။ ကျွန်တော်တို့ရဲ့  Infra မှာ တော့ Ubuntu server ပေါ်မှာ chrony ဆိုတဲ့ package ကို သုံးပြီး NTP service ကို run သွားမှာ ဖြစ်ပါတယ်။ NTP server, client တွေရဲ့ installation , configuration ပြုလုပ်ပုံကိုတော့ ဒီမှာတော့ အသေးစိတ်မပြောတော့ပါဘူး။ [chrony](../chrony/Readme.md) မှာ တစ်ချက် ကြည့်ပေးပါ။

## 3. Host resolution

Internal DNS မှာ record တွေရှိရင် /etc/hosts မလိုပါဘူး။

မရှိသေးရင် DB node သုံးလုံးမှာ -

```bash
sudo nano /etc/hosts
```

ထည့်ပါ -

```Plain text
10.2.12.6   coobs-db-lb-01
10.2.12.7   coobs-db-lb-02

10.2.12.8   coobs-db-01
10.2.12.9   coobs-db-02
10.2.12.10  coobs-db-03

10.2.12.11  coobs-etcd-01
10.2.12.12  coobs-etcd-02
10.2.12.13  coobs-etcd-03
```

Please check -

```bash
getent hosts coobs-db-01
getent hosts coobs-db-02
getent hosts coobs-db-03

getent hosts coobs-etcd-01
getent hosts coobs-etcd-02
getent hosts coobs-etcd-03
```

## 4. PostgreSQL PGDG Repository

DB node သုံးလုံးမှာ run ပါ။

အရင် repo အဟောင်းရှိရင်ရှင်းပါ -
```bash
sudo rm -f /etc/apt/sources.list.d/pgdg.list
sudo rm -f /etc/apt/sources.list.d/pgdg.sources
```


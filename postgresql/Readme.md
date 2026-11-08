# PostgreSQL 17 + Patroni 3-Node Installation & Configuration

- [PostgreSQL 17 + Patroni 3-Node Installation \& Configuration](#postgresql-17--patroni-3-node-installation--configuration)
  - [1. Hostname verify](#1-hostname-verify)
  - [2. NTP / Time synchronization verify](#2-ntp--time-synchronization-verify)
  - [3. Host resolution](#3-host-resolution)
  - [4. PostgreSQL PGDG Repository](#4-postgresql-pgdg-repository)
  - [5. Disable Default PostgreSQL Cluster](#5-disable-default-postgresql-cluster)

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
လိုအပ်တာ install -

```bash
sudo apt update
sudo apt install -y curl ca-certificates postgresql-common
```


PGDG key directory
```bash
sudo install -d /usr/share/postgresql-common/pgdg
```

Key download -
```bash
sudo curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
  --fail \
  https://www.postgresql.org/media/keys/ACCC4CF8.asc
```

Key verify -
```bash
gpg --show-key /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
```

Fingerprint အဆုံးပိုင်းမှာ -

**[EXPECTED]**
> `7FCC7D46ACCC4CF8`</br>
>

ပါရပါမယ်။

PostgreSQL official documentation ကလည်း ဒီ key + .sources method ကိုအသုံးပြုထားပါတယ်။ [PostgreSQL +1](https://www.postgresql.org/download/linux/ubuntu/?utm_source=chatgpt.com)

Repository -
```bash
sudo tee /etc/apt/sources.list.d/pgdg.sources > /dev/null <<'EOF'
Types: deb
URIs: https://apt.postgresql.org/pub/repos/apt
Suites: resolute-pgdg
Architectures: amd64
Components: main
Signed-By: /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
EOF
```

Check -

```bash
cat /etc/apt/sources.list.d/pgdg.sources
```

Finished - 
```bash
sudo apt update
```

Now -

**[EXPECTED]**
> `NO_PUBKEY`</br>
>

## 5. Disable Default PostgreSQL Cluster

ဒီအပိုင်းက အရမ်းအရေးကြီးပါတယ်။

Ubuntu/Debian PostgreSQL package က install လုပ်တဲ့အခါ 17/main ဆိုတဲ့ standalone PostgreSQL cluster အလိုအလျောက်ဖန်တီးနိုင်ပါတယ်။

Patroni သုံးမှာဆိုတော့ အဲဒါကို မလိုပါဘူး။

Patroni ကိုပဲ cluster bootstrap လုပ်ပါမယ်။


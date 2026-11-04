[<- Back to Main](../Readme.md)

ETCD01:
```command
hostname
hostnamectl
ip -br addr
```
Expected:
> coobs-etcd-01
10.2.12.11/27
>

ETCD02:
```command
hostname
hostnamectl
ip -br addr
```

> coobs-etcd-02
10.2.12.12/27
>

ETCD02:
```command
hostname
hostnamectl
ip -br addr
```

> coobs-etcd-03
10.2.12.13/27
>

အကယ်၍ Hostname မမှန်ရင် မမှန်တဲ့ node တွင် အောက်မှာ ဖော်ပြထားတဲ့ command များဖြင့် hsotname များကို ပြုပြင်ပေးပါ။

```command
sudo hostnamectl set-hostname coobs-etcd-01
```
or
```command
sudo hostnamectl set-hostname coobs-etcd-02
```
or
```command
sudo hostnamectl set-hostname coobs-etcd-03
```

etcd က distributed consensus system ဖြစ်တဲ့အတွက် node သုံးလုံးလုံး clock sync မှန်ဖို့ လိုပါမယ်။ မိမိတို့ infra တွင် NTP Server ရှိပါက ချိတ်ဆက်အသုံးပြုပါ။ အကယ်၍ မရှိပါက [ NTP (Network Time Protocol)](../../chrony/Readme.md) တွင် ကြည့်ရှုနိုင်ပါသည်။

## Name resolution

Internal DNS မှာ records ရှိပြီးသားဆို /etc/hosts မလိုပါဘူး။

မရှိသေးရင် etcd VM သုံးလုံးလုံး မှာ အောက်ပါအတိုင်းထည့်ပါ -

```bash
sudo nano /etc/hosts
```

hostname များကို define ရန်အတွက်ထည့်ပါ 
```bash
10.2.12.8    coobs-db-01
10.2.12.9    coobs-db-02
10.2.12.10   coobs-db-03

10.2.12.11   coobs-etcd-01
10.2.12.12   coobs-etcd-02
10.2.12.13   coobs-etcd-03

```

hostname မှန် / မမှန် confirm ပြန်စစ်ပါ။
```bash
getent hosts coobs-etcd-01
getent hosts coobs-etcd-02
getent hosts coobs-etcd-03
```

## Network Test

etcd node တစ်လုံးကနေ ကျန် node တွေ ping ရမရစစ်ပါ။

>**Example** `coobs-etcd-01` 
>

```bash
ping -c 2 10.2.12.12
ping -c 2 10.2.12.13
```

DB nodes တွေကိုလည်း - 

```bash
ping -c 2 10.2.12.8
ping -c 2 10.2.12.9
ping -c 2 10.2.12.10
```


## Check etcd Version

လက်ရှိ 2026-11-02 အရ stable current release က 

> etcd v3.7.3
>

ဖြစ်ပါတယ်။

v3.7.3 ကို October 22, 2026 မှာ release လုပ်ထားပြီး security/operational fixes ပါပါတယ်။ GitHub

Official docs က Linux မှာ OS package manager က etcd version ဟောင်းနေနိုင်တဲ့အတွက် pre-built official binary ကို recommend လုပ်ထားပါတယ်။ ဒါကြောင့် apt install etcd မသုံးဘဲ official binary သုံးမယ်။

[Next Step -> Installation](./installation.md)
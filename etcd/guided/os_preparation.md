[<- Back Design Plan](./design_plan.md)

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


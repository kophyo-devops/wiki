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
# ETCD Installation and Configuration 

## 1. etcd IP Plan

SSL/mTLS ကို အခုမလုပ်သေးပါဘူး။ အရင် http:// နဲ့ private network ပေါ်မှာ cluster အလုပ်လုပ်အောင်တည်ဆောက်ပြီးမှ နောက်ပိုင်း TLS ထည့်ပါမယ်။

| Hostname | VM IP | Physical Host | Role |
|----|:--:|:--:|:--:|
| coobs-etcd-01 | 10.2.12.11 | 10.2.11.27 | etcd member 1 |
| coobs-etcd-01 | 10.2.12.12 | 10.2.11.28 | etcd member 2 |
| coobs-etcd-01 | 10.2.12.13 | 10.2.11.29 | etcd member 3 |

ဒါက failure-domain distribution အရလည်း မှန်ပါတယ်။

3-node cluster မှာ -

> Members = 3
Quorum  = 2
>

Physical host တစ်လုံး down သွားရင် member ၂ လုံးကျန်သေးတဲ့အတွက် quorum ဆက်ရှိပါတယ်။

etcd မှာ -

> TCP 2379 = Client/API
TCP 2380 = etcd peer-to-peer Raft
>

ဖြစ်ပါတယ်။ Official static-cluster configuration မှာလည်း member ၃ လုံးကို initial-cluster နဲ့ predefine လုပ်ပြီး 2380 ကို peer communication အတွက်၊ 2379 ကို client API အတွက်သုံးပါတယ်။

## Phase 1

အောက်ကအပိုင်းကို etcd VM သုံးလုံးစလုံးမှာ လုပ်ပါ။

### 1.1 Hostname စစ်ပါ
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

## Phase 1.2 NPT ( Network Time Protocol )
etcd သည် distributed consensus system ဖြစ်တဲ့အတွက် node သုံးလုံးလုံး clock sync ဖြစ်ပြီး node 3 လုံး time မှန်ဖို့ လိုပါမယ်။

node 3 လုံးမှာ စစ်ပါ။
```command
timedatectl
chronyc sources -v
chronyc tracking
```
Expected:
>System clock synchronized: yes
NTP service: active

Timezone ကို သတ်မှတ်ထားသည့် timezone မှာ ထားပေးပါ။ မြန်မာဆိုရင် Asia/Yangon ထားကြပါတယ်။
```command
sudo timedatectl set-timezone Asia/Yangon
```

Timezone ပြောင်းမပြောင်း စစ်ဆေးပါ။
```command
timedatectl
```

အကယ်၍ node 3 လုံးသည် အချိန်လည်းမမှန် ntp server နှင့် connect ထားချင်းလည်းမရှိပါက။ note 3 လုံးတွင် npt server နှင့်ချိတ်ဆက်ရန် အတွက် ယခု setup ပြုလုပ်သည့် infra တွင် chrony ntp server ကို အသုံးပြုထားသည့် အတွက် node 3 လုံးတွင် chrony ntp client ကို ထည့်သွင်းချိတ်ဆက်သည့် process ကို ပြသပေးပါမည်။


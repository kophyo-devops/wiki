# ETCD Installation and Configuration 

## 1. etcd IP Plan



## Phase 1

အောက်ကအပိုင်းကို etcd VM သုံးလုံးစလုံးမှာ လုပ်ပါ။

### 1.1 Hostname စစ်ပါ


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


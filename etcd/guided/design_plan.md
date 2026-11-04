# Design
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

[OS Preparation ပြုလုပ်ရန် နှိပ်ပါ။](./os_preparation.md)
<button>OS Preparation ပြုလုပ်ရန် နှိပ်ပါ။</button> (./os_preparation.md)
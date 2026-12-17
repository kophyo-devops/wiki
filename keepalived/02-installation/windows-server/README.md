# Windows Server — High Availability Alternatives

[မာတိကာ](../../README.md#toc) · [OS Installation](../README.md)

Windows Server မှာ Keepalived native installation မရှိပါ။ Linux VM များကို Hyper-V ပေါ်မှာတင်ပြီး Keepalived သုံးနိုင်သလို workload အလိုက် Microsoft Network Load Balancing (NLB) သို့ Failover Clustering ကို သုံးနိုင်ပါတယ်။ NLB သည် traffic ဖြန့်ဝေခြင်းဖြစ်ပြီး Keepalived active/backup VRRP failover နှင့် တူညီခြင်းမရှိပါ။ Failover Clustering က supported clustered role အတွက် ဖြစ်ပါတယ်။

## Windows Server NLB lab overview

Supported Windows Server edition/version၊ network mode နှင့် workload compatibility အရ node နှစ်စက်ပြင်ပါ။ IIS stateless HTTP service ကဲ့သို့ workload နဲ့ isolated lab စမ်းနိုင်ပါတယ်။ Stateful database failover အတွက် NLB ကို အစားထိုးမသုံးပါနှင့်။

Administrator PowerShell:

```powershell
Get-WindowsFeature NLB
Install-WindowsFeature NLB -IncludeManagementTools
Get-Command -Module NetworkLoadBalancingClusters
Get-NetAdapter
```

Feature ကို node နှစ်စက်လုံးမှာ တင်ပြီး NLB Manager မှ New Cluster၊ NIC၊ cluster IP (reserved 192.168.50.100 ဥပမာ)၊ unicast/multicast mode နှင့် approved port rules သတ်မှတ်ပါ။ Add Host to Cluster ဖြင့် second node ထည့်ပါ။ Switch/hypervisor MAC policy နှင့် network mode ကို Microsoft guide အတိုင်း validation လုပ်ပါ။ NLB cluster ကို existing Keepalived VIP နှင့် တပြိုင်နက် မသုံးပါနှင့်။

```powershell
Get-NlbCluster
Get-NlbClusterNode
Test-NetConnection 192.168.50.100 -Port 80
```

## Failover Clustering

Supported workload အတွက် Failover Clustering feature၊ storage/network/quorum design နှင့် Validate a Configuration wizard သို့ Test-Cluster ကို သုံးပါ။ Production မတိုင်မီ supported architecture ကို Microsoft requirements နှင့် တိုက်စစ်ပါ။ ဒီစာမျက်နှာက Keepalived အစားထိုးနည်းရွေးချယ်ရန် guide ဖြစ်ပြီး full Windows cluster implementation မဟုတ်ပါ။

References: [Microsoft NLB](https://learn.microsoft.com/en-us/windows-server/networking/technologies/Network-Load-Balancing) · [Guest clustering](https://learn.microsoft.com/en-us/windows-server/networking/sdn/manage/guest-clustering).

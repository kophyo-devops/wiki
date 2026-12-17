# Phase 05 — Production, Troubleshooting & Handover

[မာတိကာ](../README.md#toc)

## Production readiness

VM နှစ်စက်ကို မတူသော failure domain/ESXi host မှာထားနိုင်ရန် စီစဉ်ပါ။ VIP ကို IPAM မှ reserve လုပ်ပါ။ VRID collision၊ duplicate IP၊ VLAN/ARP behavior၊ VRRP protocol 112 peer reachability၊ vSwitch/port-group security policy နှင့် application ports ကို စစ်ပါ။ Virtual MAC သုံးမည်ဆိုပါက hypervisor support ကို သီးခြားစစ်ပါ။ Config backup၊ change approval၊ maintenance window၊ monitoring နှင့် rollback ကို ကြိုတင်အတည်ပြုပါ။

## Change procedure

Backup node မှ စတင်ပြောင်းပြီး config validation လုပ်ပါ။ Healthy active node ရှိနေကြောင်း အတည်ပြုပါ။ Planned switchover ပြီး client test အောင်မှ former active node ပြောင်းပါ။ Config reload/restart သည် VIP transition ဖြစ်နိုင်လို့ change window တွင်လုပ်ပါ။

## Troubleshooting

| Symptom | စစ်ရန် |
|---|---|
| VIP မပေါ် | systemctl၊ logs၊ health script exit၊ NIC၊ config syntax |
| Both nodes MASTER | VRRP packet capture၊ protocol 112၊ peer IP/VRID၊ split brain |
| VIP ရှိပေမဲ့ client မရ | ARP/neighbor cache၊ firewall၊ HAProxy listener၊ routing |
| VIP လှုပ်နေ | Health check flapping၊ priority၊ preemption policy၊ packet loss |
| HAProxy backend DOWN | HAProxy stats နှင့် actual backend health စစ် |

```bash
sudo systemctl status keepalived haproxy --no-pager
sudo journalctl -u keepalived -n 100 --no-pager
ip -br addr
sudo tcpdump -ni ens192 'ip proto 112 or arp'
sudo /etc/keepalived/check-haproxy.sh
```

Split brain ဖြစ်လျှင် change owner အတည်ပြုချက်နှင့် console access ဖြင့် node တစ်ခုကို service path မှ isolate လုပ်ပြီး VIP owner တစ်ခုတည်း ဖြစ်အောင် restore လုပ်ပါ။ VIP ကို manual add လုပ်ပြီး duplicate ဖန်တီးခြင်း မလုပ်ပါနှင့်။

## Rollback

Healthy peer နှင့် actual VIP ownership စစ်ပြီးမှ affected node ကို change plan အတိုင်း stop/restore လုပ်ပါ။

```bash
sudo cp -a /etc/keepalived/keepalived.conf.pre-change /etc/keepalived/keepalived.conf
sudo keepalived --config-test -f /etc/keepalived/keepalived.conf
sudo systemctl restart keepalived
```

Backup file ရှိကြောင်း စစ်ပါ။ Legacy version တွင် config-test option မရလျှင် သက်ဆိုင်ရာ prevalidated configuration နှင့် controlled procedure သုံးပါ။ Restart မတိုင်မီ traffic impact အတည်ပြုပါ။

## Handover checklist

- [ ] Node IP, VIP, NIC, VLAN, VRID, priorities, OS/package versions
- [ ] Config and health script backup, permissions, firewall rules
- [ ] Preemption/failback policy, network partition recovery
- [ ] Daily VIP ownership, service health and alert review
- [ ] UAT evidence, actual recovery time, application retry test
- [ ] Change/rollback owner, escalation and maintenance schedule

Production အတွက် design, OS support, performance နှင့် failure testing အတည်ပြုချက် လိုပါတယ်။

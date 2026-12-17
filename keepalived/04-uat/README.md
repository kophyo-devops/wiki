# Phase 04 — Lab & UAT

[မာတိကာ](../README.md#toc) · [Production →](../05-production/README.md)

Client VM ကို VIP subnet/route reachable network မှာ သီးခြားထားပါ။ Node နှစ်စက်မှာ ip -br addr ဖြင့် VIP owner စစ်ပါ။ Test မတိုင်မီ console access နှင့် rollback plan ရှိရမယ်။

```bash
while true; do
  date -Ins
  curl --max-time 2 -fsS http://192.168.50.100/ || echo FAILED
  sleep 1
done
```

## Test cases

| ID | Action (isolated lab only) | Expected result |
|---|---|---|
| UAT-01 | Both nodes healthy | VIP တစ်စက်တည်း ပိုင်၊ client success |
| UAT-02 | Active node: sudo systemctl stop haproxy | Health check fail၊ backup VIP ရယူ |
| UAT-03 | sudo systemctl start haproxy | Preemption policy အတိုင်း failback / stay |
| UAT-04 | Active node: sudo systemctl stop keepalived | Backup VIP ရယူ |
| UAT-05 | Active VM power off (hypervisor lab) | Backup takeover၊ connection recovery တိုင်း |
| UAT-06 | Restore VM/service | VIP duplicate မရှိ၊ policy အတိုင်း owner |
| UAT-07 | Both HAProxy unhealthy | VIP absent ဖြစ်နိုင်၊ alert escalation |
| UAT-08 | Approved rollback | Connectivity နှင့် ownership restored |

Network partition/VRRP block test ကို isolated network မှာ console နှင့် fencing/recovery plan ရှိမှ လုပ်ပါ။ Production link ကို တိုက်ရိုက်မဖြုတ်ပါနှင့်။

```bash
sudo journalctl -u keepalived --since '10 minutes ago' --no-pager
sudo tcpdump -ni ens192 'ip proto 112 or arp'
ip -br addr
ip neigh
```

Actual outage duration၊ failed requests၊ VIP transition timestamps၊ old TCP sessions၊ recovery behavior နှင့် client retry ကို မှတ်တမ်းတင်ပါ။ Advert interval 1s ကို RTO 1s အာမခံချက်ဟု မယူဆပါနှင့်။ Pass/fail threshold ကို service owner သတ်မှတ်ပါ။

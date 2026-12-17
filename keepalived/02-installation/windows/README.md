# Windows 10 / 11 — Keepalived Lab Client

[မာတိကာ](../../README.md#toc) · [OS Installation](../README.md)

Keepalived သည် Windows native service မဟုတ်ပါ။ Windows workstation မှာ Hyper-V (supported edition/hardware လိုအပ်)၊ VMware သို့မဟုတ် အခြား hypervisor ဖြင့် Linux VM နှစ်စက်သုံးပါ။ VM NIC တွေကို approved isolated virtual network မှာချိတ်ပြီး Ubuntu guide အတိုင်း Keepalived တင်ပါ။ WSL2 default NAT networking ကို production VRRP topology အဖြစ် မယူဆပါနှင့်။

## Client test (PowerShell)

```powershell
Get-NetIPConfiguration
Test-NetConnection 192.168.50.100 -Port 80
curl.exe --max-time 3 http://192.168.50.100/
Get-NetNeighbor -AddressFamily IPv4
```

Failover test အတွင်း client request အောင်မြင်ချိန်၊ timeout နဲ့ recovery ကို မှတ်ထားပါ။ Windows Firewall ကို အကုန်မပိတ်ပါနှင့်။

[Ubuntu 24.04](../ubuntu/24.04-lts/README.md) · [Ubuntu 26.04.1 LTS](../ubuntu/26.04.1-lts/README.md) · [Windows Server alternatives](../windows-server/README.md)

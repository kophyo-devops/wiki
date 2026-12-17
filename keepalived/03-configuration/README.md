# Phase 03 — Configuration & Health Check

[← Installation](../02-installation/README.md) · [မာတိကာ](../README.md#toc) · [UAT →](../04-uat/README.md)

## 1. Prepare both HAProxy nodes

[HAProxy guide](../../ha_proxy/Readme.md) အတိုင်း backend configuration တူညီအောင် တင်ပါ။ HAProxy bind :80 သုံးထားပါက VIP မပိုင်သေးတဲ့ node မှာပါ listener တက်နိုင်ပါတယ်။ Physical IP မှ access ကို firewall ဖြင့် ထိန်းပါ။ VIP တစ်ခုတည်းကို bind လုပ်မယ်ဆိုရင် nonlocal bind design ကို သီးခြားစစ်ရပါမယ်။

```bash
ip -br addr
sudo systemctl is-active haproxy
curl -fsS http://127.0.0.1/
sudo install -d -m 755 /etc/keepalived
if sudo test -f /etc/keepalived/keepalived.conf; then
  sudo cp -a /etc/keepalived/keepalived.conf /etc/keepalived/keepalived.conf.pre-change
fi
```

## 2. Health check script

Process health နှင့် local listening service ကို စစ်ပါ။ Backend အားလုံး shared failure ဖြစ်လျှင် VIP အပြောင်းအလဲက မဖြေရှင်းနိုင်သဖြင့် health condition ကို application owner နှင့် သတ်မှတ်ပါ။ ဥပမာ HAProxy process active ဖြစ်မဖြစ် နှင့် TCP listener တက်မတက် စစ်တဲ့ script:

```bash
sudo tee /etc/keepalived/check-haproxy.sh >/dev/null <<'EOF'
#!/bin/sh
/usr/bin/systemctl is-active --quiet haproxy || exit 1
/usr/bin/ss -H -lnt 'sport = :80' | /usr/bin/grep -q . || exit 1
exit 0
EOF
sudo chown root:root /etc/keepalived/check-haproxy.sh
sudo chmod 0755 /etc/keepalived/check-haproxy.sh
sudo /etc/keepalived/check-haproxy.sh
echo $?
```

Exit 0 ဆိုရင် health check pass ဖြစ်ပါတယ်။ Command absolute paths ကို OS အလိုက် command -v ဖြင့် စစ်ပါ။ Script နှင့် parent directory ကို untrusted user မပြင်နိုင်အောင်ထားပါ။ Production application-level health endpoint သုံးလျှင် timeout နှင့် false failover risk ထည့်တွက်ပါ။

## 3. LB01 configuration

sudoedit /etc/keepalived/keepalived.conf

```text
global_defs {
    router_id LB01
    enable_script_security
    script_user root
}
vrrp_script chk_haproxy {
    script "/etc/keepalived/check-haproxy.sh"
    interval 2
    timeout 1
    fall 2
    rise 2
    weight 0
}
vrrp_instance VI_51 {
    state BACKUP
    interface ens192
    virtual_router_id 51
    priority 150
    advert_int 1
    unicast_src_ip 192.168.50.10
    unicast_peer {
        192.168.50.11
    }
    virtual_ipaddress {
        192.168.50.100/24 dev ens192
    }
    track_script {
        chk_haproxy
    }
}
```

## 4. LB02 configuration

LB01 config တစ်ခုလုံးကို နမူနာယူပြီး အောက်ကတန်ဖိုးများသာ ပြောင်းပါ။

| Parameter | LB02 |
|---|---|
| router_id | LB02 |
| priority | 100 |
| unicast_src_ip | 192.168.50.11 |
| unicast_peer | 192.168.50.10 |
| interface | LB02 actual NIC |

VRID နှင့် VIP တူညီရမယ်။ Weight 0 health check failure က instance ကို FAULT state ရောက်စေနိုင်တယ်။ Both nodes unhealthy ဖြစ်ရင် VIP owner မရှိနိုင်တာ expected behavior ပါ။

Default preemption အစား controlled failback လိုပါက node နှစ်ခုလုံး၏ vrrp_instance အတွင်း nopreempt ထည့်ပါ။ Initial state BACKUP ထားပါ။ Existing configuration နဲ့ version compatibility ကို local manual ဖြင့်စစ်ပါ။

## 5. Validate then start

```bash
sudo keepalived --config-test -f /etc/keepalived/keepalived.conf
sudo systemctl enable --now keepalived
sudo journalctl -u keepalived -n 50 --no-pager
ip -br addr
```

Legacy version မှ config-test option မပံ့ပိုးလျှင် keepalived --help နှင့် man page ကို စစ်ပါ။ Existing instance နှင့် တပြိုင်နက် foreground daemon မဖွင့်ပါနှင့်။ Isolated lab ထဲတွင် console access နဲ့သာ test လုပ်ပါ။

Reference: [Keepalived configuration manual](https://www.keepalived.org/documentation/keepalived-conf/).

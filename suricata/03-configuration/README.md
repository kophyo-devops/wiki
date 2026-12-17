# Phase 03 — Configuration

← [Phase 02 — Installation](../02-installation/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 04 — User Guide](../04-user-guide/README.md) →

<a name="page-toc"></a>

## မာတိကာ (Table of Contents)

- [Configuration File](#configuration)
- [EVE JSON & Interface](#eve-json)
- [Validation & Rollback](#validation)

<a name="configuration"></a>

## Configuration File

/etc/suricata/suricata.yaml ကို edit လုပ်ပါ။ အောက်က YAML က ရှိပြီးသား section တွေထဲမှာ ပြင်ရမယ့် snippet ဖြစ်ပြီး config အပြည့်အစုံ မဟုတ်ပါ။ Interface နဲ့ subnet ကို lab အတိုင်း ပြောင်းပါ။

```yaml
vars:
  address-groups:
    HOME_NET: "[192.168.50.0/24]"
    EXTERNAL_NET: "!$HOME_NET"
af-packet:
  - interface: ens192
    cluster-id: 99
    cluster-type: cluster_flow
    defrag: yes
```

<a name="eve-json"></a>

## EVE JSON & Interface

EVE JSON output ကို မူလ outputs section မှာ enabled ဖြစ်ကြောင်း စစ်ပါ။ systemd unit ရဲ့ capture interface setting နဲ့ ကိုက်ညီဖို့ systemctl cat suricata ကိုကြည့်ပါ။

<a name="validation"></a>

## Validation & Rollback

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl restart suricata
sudo tail -n 5 /var/log/suricata/eve.json | jq .
```

Config test မအောင်မြင်လျှင် restart မလုပ်ဘဲ backup ပြန်ယူပါ။ Management interface ကို monitoring interface နဲ့ သီးခြားထားနိုင်ပါတယ်။

---

[↑ ဒီစာမျက်နှာ မာတိကာ](#page-toc) · ← [Phase 02 — Installation](../02-installation/README.md) · [Suricata မာတိကာ](../README.md#suricata-toc) · [Phase 04 — User Guide](../04-user-guide/README.md) →

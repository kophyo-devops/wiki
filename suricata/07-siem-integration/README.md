# Phase 07 — SIEM Integration

Suricata ရဲ့ /var/log/suricata/eve.json ကို log shipper က JSON lines အဖြစ် ဖတ်ပြီး SIEM သို့ ပို့နိုင်ပါတယ်။ Elastic၊ Wazuh စတဲ့ platform တွေမှာ alert နဲ့ flow event တွေကို သီးသန့် index သို့မဟုတ် parser နဲ့ စုစည်းပါ။

```bash
sudo tail -n 1000 /var/log/suricata/eve.json | jq -r 'select(.event_type=="alert") | .alert.signature' | sort | uniq -c | sort -nr
```

Dashboard မှာ alert count၊ top signatures၊ source/destination၊ packet loss၊ ingestion delay ကို ထည့်ပါ။ SIEM ပို့ရာမှာ TLS၊ least privilege၊ disk buffering နဲ့ retention policy သတ်မှတ်ပါ။ Alert တစ်ခုကို SIEM ထိ ရောက်ကြောင်း timestamp နဲ့ signature_id တိုက်စစ်ပါ။

[မာတိကာ](../README.md)

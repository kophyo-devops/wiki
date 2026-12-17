# Phase 03 — Infrastructure Monitoring

[မာတိကာသို့](../README.md)

<img src="../assets/exporter-flow.svg" alt="exporter flow" width="960" />

<img src="../assets/targets-ui.svg" alt="targets ui" width="960" />

## 1. Node Exporter

Linux VM တစ်လုံးရဲ့ CPU၊ RAM၊ Disk၊ Network နဲ့ OS Metrics တွေယူဖို့ Node Exporter သုံးပါတယ်။ APP နဲ့ DB VM နှစ်လုံးစလုံးမှာ အောက်ပါအတိုင်း Install လုပ်ပါ။

```bash
sudo apt update
sudo apt install -y prometheus-node-exporter
sudo systemctl enable --now prometheus-node-exporter
sudo systemctl status prometheus-node-exporter
curl -fsS http://localhost:9100/metrics
```

TCP 9100 ကို Monitoring Server IP ကသာ ခေါ်နိုင်အောင် Firewall မှာ သတ်မှတ်ပါ။ SSH နဲ့ ဝင်ထားချိန် Firewall ကို မစစ်ဘဲ Enable မလုပ်ပါနဲ့။

[scrape-jobs.yml](./scrape-jobs.yml) ထဲက linux Job ကို MON ရဲ့ prometheus.yml ထဲမှာ scrape_configs အောက် ထည့်ပါ။ IP ပြောင်းပြီး promtool check config နဲ့ စစ်၊ Service Reload လုပ်ပါ။ up{job="linux"} က Target နှစ်လုံးအတွက် 1 ပြရပါမယ်။

## 2. Linux Metrics တွက်ချက်နည်း

| ကြည့်ချင်တဲ့အရာ | PromQL |
| --- | --- |
| CPU အသုံးပြုမှု (%) | 100*(1-avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m]))) |
| RAM အသုံးပြုမှု (%) | 100*(1-node_memory_MemAvailable_bytes/node_memory_MemTotal_bytes) |
| Root Disk အသုံးပြုမှု (%) | 100*(1-node_filesystem_avail_bytes{mountpoint="/"}/node_filesystem_size_bytes{mountpoint="/"}) |
| Network Receive (bit/s) | rate(node_network_receive_bytes_total{device!="lo"}[5m])*8 |
| Disk Read (byte/s) | rate(node_disk_read_bytes_total[5m]) |

Load Average ကို CPU Percentage လို့ မယူဆပါနဲ့။ Core အရေအတွက် မတူတဲ့ Server တွေကို နှိုင်းရင် Core Count ထည့်စဉ်းစားပါ။ Disk Space ကျန်နေပေမယ့် Inode ပြည့်တာမျိုးလည်း ဖြစ်နိုင်လို့ သီးခြားစစ်ပါ။

## 3. Blackbox Exporter

Application က အတွင်းမှာ Run နေပေမယ့် User ဘက်က Website ဖွင့်မရတာ ဖြစ်နိုင်ပါတယ်။ Blackbox Exporter က Client တစ်ယောက်လို HTTP၊ TCP၊ DNS၊ ICMP စမ်းပေးနိုင်ပါတယ်။

```bash
sudo apt install -y prometheus-blackbox-exporter
systemctl cat prometheus-blackbox-exporter
```

Service သုံးနေတဲ့ Config Path ကို စစ်ပြီး [blackbox.yml](./blackbox.yml) နဲ့ ကိုက်ညီအောင် ပြင်ပါ။ မူရင်း Config Backup ယူထားပါ။ Restart ပြီး စမ်းကြည့်ပါ။

```bash
curl -G http://localhost:9115/probe \
  --data-urlencode target=https://example.com \
  --data-urlencode module=http_2xx
```

probe_success က Probe အောင်မြင်မှု၊ probe_http_status_code က HTTP Status၊ probe_duration_seconds က စုစုပေါင်းကြာချိန်ပါ။ Certificate ကျန်တဲ့ရက်ကို (probe_ssl_earliest_cert_expiry-time())/86400 နဲ့ တွက်နိုင်ပါတယ်။ Private CA သုံးရင် Trust ကို ပြင်ပါ။ TLS Verification မပိတ်ပါနဲ့။ ICMP အတွက် လိုအပ်တဲ့ Capability ကိုသာ ပေးပါ။

## 4. SNMP Exporter

Cisco Switch၊ Firewall နဲ့ Storage တွေကို SNMP နဲ့ စောင့်ကြည့်နိုင်ပါတယ်။ SNMP Exporter Version နဲ့ ကိုက်ညီတဲ့ Generator၊ Vendor MIB တွေကို သုံးပြီး snmp.yml ထုတ်ပါ။ network_v3 ဆိုတဲ့ Authentication Profile ကို SNMPv3 authPriv နဲ့ သတ်မှတ်ပါ။ Read-only Account သုံးပြီး Password တွေကို Git ထဲ မထည့်ပါနဲ့။

Exporter ကနေ Network Device ဆီ UDP 161၊ Prometheus ကနေ Exporter ဆီ TCP 9116 လိုပါတယ်။ if_mib Module ကို စမ်းပြီးမှ scrape-jobs.yml ထဲက snmp Job ထည့်ပါ။

```promql
rate(ifHCInOctets[5m])*8
rate(ifHCOutOctets[5m])*8
```

Interface Speed ရှိတဲ့ Series တွေအတွက် ifHighSpeed*1000000 နဲ့ စားပြီး Utilization တွက်နိုင်ပါတယ်။ Administratively Down ထားတဲ့ Port တိုင်းကို Critical Alert မထုတ်သင့်ပါဘူး။ Vendor အလိုက် CPU၊ Temperature၊ Storage Metrics မတူနိုင်လို့ MIB နဲ့ Firmware ကိုက်ညီမှုကို စစ်ပါ။

## 5. ပြဿနာဖြစ်တဲ့အခါ

up=0 ဆို DNS၊ Route၊ TCP၊ Firewall၊ TLS နဲ့ Timeout ကို အစဉ်လိုက် စစ်ပါ။ Blackbox ရဲ့ up=1 ဖြစ်ပြီး probe_success=0 ဆို Exporter ကောင်းပေမယ့် Service Probe မအောင်မြင်တာ ဖြစ်ပါတယ်။ SNMP Timeout ဆို ACL၊ User၊ Security Level၊ Device Load နဲ့ Module Size ကို စစ်ပါ။

Lab မှာ Linux VM နှစ်လုံး၊ HTTPS Endpoint တစ်ခု၊ ခွင့်ပြုချက်ရှိတဲ့ SNMP Device တစ်လုံးကို စမ်းပါ။ ပုံမှန်အခြေအနေ၊ ပြဿနာဖြစ်ချိန်နဲ့ ပြန်ကောင်းချိန်ကို မှတ်ထားပါ။

## 6. Node Exporter Target ကို သေချာစစ်ခြင်း

MON မှာ အောက်ပါ Command တွေ Run ပါ။ IP ကို Lab IP နဲ့ အစားထိုးပါ။
```bash
curl -fsS http://192.0.2.20:9100/metrics | grep '^node_cpu_seconds_total' | head
curl -fsSG http://127.0.0.1:9090/api/v1/query --data-urlencode 'query=up{job="linux"}'
```

UFW သုံးနေပြီး အခြား Broad Allow Rule မရှိကြောင်း စစ်ပြီးမှ APP/DB VM မှာ Monitoring IP ကို ခွင့်ပြုပါ။
```bash
sudo ufw status numbered
sudo ufw allow from 192.0.2.10 to any port 9100 proto tcp
```

## 7. Blackbox Job တစ်ခုလုံး ထည့်ခြင်း

HTTP/TCP/ICMP ကို Module သီးခြားသုံးပါ။ Prometheus မှာ [scrape-jobs.yml](./scrape-jobs.yml) ထဲက website Job ကို ထည့်ပြီး HTTP URL အစား TCP Endpoint စမ်းချင်ရင် module ကို tcp_connect၊ Target ကို hostname:port အဖြစ် ပြောင်းပြီး Job Name သီးခြားပေးပါ။ Blackbox Exporter ရဲ့ /probe?debug=true က Probe Error ကို ပိုအသေးစိတ် ပြပါတယ်။
```bash
curl -fsSG http://127.0.0.1:9115/probe --data-urlencode 'target=example.com:443' --data-urlencode 'module=tcp_connect' --data-urlencode 'debug=true'
```

## 8. SNMP Exporter Binary နဲ့ SNMPv3

MON မှာ amd64 Official Archive ကို ရွေးပြီး SHA256 စစ်ပါ။ snmp.yml ပါတဲ့ Release Archive ကို Extract လုပ်ပါ။ Config မှာ if_mib Module ရှိမရှိ စစ်ပါ။ Existing Module ကို မဖျက်ဘဲ auths အောက် network_v3 Profile ထည့်နိုင်ပါတယ်။ [snmp-auth.example.yml](./snmp-auth.example.yml) မှာ နမူနာရှိပါတယ်။ Password တွေကို Git မှာ မသိမ်းပါနဲ့။
```bash
read -rp 'SNMP exporter version without v: ' V
cd /tmp
wget "https://github.com/prometheus/snmp_exporter/releases/download/v$V/snmp_exporter-$V.linux-amd64.tar.gz"
sha256sum "snmp_exporter-$V.linux-amd64.tar.gz"
# Official checksum တိုက်စစ်ပြီးမှ Extract လုပ်ပါ။
tar xzf "snmp_exporter-$V.linux-amd64.tar.gz"
cd "snmp_exporter-$V.linux-amd64"
sudo apt install -y snmp
# snmp.yml ရဲ့ auths အောက်မှာ network_v3 ကို ပြင်ပါ။
./snmp_exporter --config.file=snmp.yml --web.listen-address=127.0.0.1:9116
```

နောက် Terminal မှာ ခွင့်ပြုထားတဲ့ Switch ကို Probe လုပ်ပါ။
```bash
curl -fsSG http://127.0.0.1:9116/snmp --data-urlencode 'target=192.0.2.40' --data-urlencode 'auth=network_v3' --data-urlencode 'module=if_mib'
```

Production အတွက် Dedicated Account၊ protected Config၊ systemd Service နဲ့ Restart Policy ထည့်ပါ။ Vendor MIB အသစ်လိုရင် Generator ရဲ့ Source Tag ကို Exporter Tag နဲ့ တူအောင် ရွေးပြီး MIB dependencies ပြင်ဆင်၊ generator.yml မှာ walk နဲ့ lookup သတ်မှတ်၊ generated snmp.yml ကို staging မှာ စစ်ပါ။ Device တစ်ခုစီအလိုက် MIB ဖိုင် လိုအပ်တာကြောင့် Vendor MIB အားလုံးကို ဒီ repo မှာ မထည့်ထားပါဘူး။

## 9. Interface Utilization နမူနာ

```promql
100 * rate(ifHCInOctets[5m]) * 8 / (ifHighSpeed * 1000000)
(ifOperStatus != 1) and on(instance,ifIndex) (ifAdminStatus == 1)
```

Metric Labels တူမှ ပထမ Query တွက်လို့ရပါမယ်။ Speed 0 ဖြစ်တဲ့ Virtual Interface ကို Filter လုပ်ပါ။ ဒုတိယ Query မှာ Critical Interface Label ကို ထပ်ကန့်သတ်ပြီးမှ Alert ထုတ်ပါ။

ကိုးကားရန်: https://github.com/prometheus/node_exporter · https://github.com/prometheus/blackbox_exporter · https://github.com/prometheus/snmp_exporter


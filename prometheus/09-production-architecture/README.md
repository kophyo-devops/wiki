# Phase 09 — Production Architecture

[မာတိကာသို့](../README.md)

<img src="../assets/ha-thanos.svg" alt="ha thanos" width="960" />

<img src="../assets/production-security.svg" alt="production security" width="960" />

## 1. High Availability

Prometheus နှစ်လုံးက Target တူတူကို သီးခြား Scrape လုပ်ပါတယ်။ PostgreSQL Primary/Replica လို Local TSDB အချင်းချင်း Replicate လုပ်တာ မဟုတ်ပါဘူး။ VM နှစ်လုံးကို မတူတဲ့ Failure Domain မှာထားပြီး Local Disk သီးခြားပေးပါ။

Cluster Label တူပြီး Replica Label ကွာရပါမယ်။ Alertmanager Peer အားလုံးကို Prometheus နှစ်လုံးစလုံးက တိုက်ရိုက် Alert ပို့ပါ။ Alert Label ထဲက replica ကို ဖယ်ထားမှ Duplicate Alert ကို ခွဲစီမံနိုင်ပါမယ်။ Alertmanager Peer တွေအတွက် TCP/UDP 9094 လိုပါတယ်။

```mermaid
flowchart LR
 A[Targets] --- P1[Prometheus A]
 A --- P2[Prometheus B]
 P1 --> S1[Sidecar A]
 P2 --> S2[Sidecar B]
 S1 --> O[Object storage]
 S2 --> O
 O --> SG[Store gateway]
 S1 --> Q[Thanos Query]
 S2 --> Q
 SG --> Q
 Q --- G[Grafana]
 P1 --> AM[Alertmanager peers]
 P2 --> AM
```

Thanos Query က Replica Label ကို အခြေခံပြီး Series တွေကို Deduplicate လုပ်ပေးပါတယ်။ Load Balancer တစ်ခုတည်း ထည့်ရုံနဲ့ History Gap ကို ဖြည့်မပေးနိုင်ပါဘူး။

## 2. Thanos နဲ့ Long-term Storage

Thanos Sidecar က TSDB Block တွေကို Object Storage ဆီ ပို့ပြီး StoreAPI ထုတ်ပေးပါတယ်။ Block Upload လုပ်မယ်ဆို သုံးနေတဲ့ Version ရဲ့ Documentation အတိုင်း Min/Max Block Duration (ပုံမှန်အားဖြင့် 2h) ကို ညီအောင်ထားပါ။ Object Storage မရတဲ့အချိန်ကို ခံနိုင်ဖို့ Local Retention လုံလောက်ရပါမယ်။

Store Gateway က Object Storage ထဲက History ကို ဖတ်ပေးပြီး Compactor က Block Compaction၊ Downsampling နဲ့ Retention ကို စီမံပေးပါတယ်။ Supported Partitioning မရှိရင် သက်ဆိုင်တဲ့ Block Stream တစ်ခုအတွက် Active Compactor တစ်ခုသာ ထားပါ။ Object Storage က လတ်တလော WAL အားလုံးရဲ့ Backup မဟုတ်ပါဘူး။

Grafana၊ Query Layer နဲ့ Alertmanager တို့ကိုပါ Redundancy ထည့်မှ End-to-end HA ရပါမယ်။ Mimir သို့မဟုတ် VictoriaMetrics သုံးရင် Remote Write၊ Tenant Authentication နဲ့ Deduplication အလုပ်လုပ်ပုံကို သီးခြားစစ်ပါ။

## 3. Storage Sizing

Target 100၊ တစ်ခုလျှင် Series 1,000၊ Scrape Interval 15s ဆို တစ်စက္ကန့် Sample 6,667 ခန့် ရပါတယ်။ Sample တစ်ခု 2 bytes၊ Retention 30d ဆို Replica တစ်လုံးအတွက် Compressed Samples 34.56 GB ခန့် ဖြစ်ပါတယ်။ 50% Margin ထပ်ပေါင်းရင် 51.84 GB ဖြစ်ပေမယ့် အပြီးသတ် Disk Size မဟုတ်သေးပါဘူး။

WAL၊ Index၊ Cardinality၊ Churn၊ Compaction အချိန် Disk အသုံးပြုမှုကို လက်တွေ့တိုင်းပါ။ Local TSDB အတွက် Supported Filesystem သုံးပြီး NFS ကို ရှောင်ပါ။ Retention Setting က Version အလိုက် ကွာနိုင်ပါတယ်။ Sharding က Target တွေကို ခွဲယူတာဖြစ်ပြီး Replication က Target တူတူကို ထပ်ယူတာပါ။

## 4. Federation နဲ့ Remote Write

Federation က /federate Endpoint မှာ honor_labels နဲ့ match[] သုံးပြီး ရွေးထားတဲ့ Metric တွေကို Central Prometheus က ယူတာပါ။ History အကုန် Replicate လုပ်တာ မဟုတ်ပါဘူး။

Remote Write က စုဆောင်းထားတဲ့ Samples တွေကို Backend ဆီ ပို့ပါတယ်။ TLS၊ Authentication၊ Queue Size နဲ့ Backlog ကို စစ်ပါ။ Backend မရတာ ကြာလွန်းပြီး WAL Retention ကျော်ရင် Data ဆုံးရှုံးနိုင်ပါတယ်။ [ha-config.yml](./ha-config.yml) ကို မူရင်း Configuration နဲ့ သင့်တော်သလို ပေါင်းပါ။ Backend URL နဲ့ Secret File တကယ်မရှိသေးရင် Remote Write မဖွင့်ပါနဲ့။

## 5. Security

Management VLAN သီးခြားထားပြီး Monitoring Source IP တွေကသာ Exporter Port ခေါ်နိုင်အောင် ACL သတ်မှတ်ပါ။ Network Device တွေမှာ SNMPv3 authPriv၊ HTTP Metrics မှာ TLS Verification နဲ့ CA Trust သုံးပါ။ Service Account ကို root မသုံးဘဲ Grafana မှာ RBAC၊ VPN သို့မဟုတ် SSO ထည့်ပါ။

[web.yml.example](./web.yml.example) မှာ TLS နဲ့ bcrypt Basic Auth နမူနာ ရှိပါတယ်။ ကိုယ့် Certificate၊ Key နဲ့ Password Hash ထည့်ပြီးမှ သုံးပါ။ promtool check web-config နဲ့ စစ်ပြီး --web.config.file Flag သတ်မှတ်ပါ။ Admin API နဲ့ Lifecycle API ကို မလိုရင် ပိတ်ထားပါ။ Secret တွေကို Protected File သို့မဟုတ် OpenBao နဲ့ စီမံပြီး Rotation အစီအစဉ်ထားပါ။

## 6. Backup နဲ့ DR

Prometheus Configuration၊ Rules၊ Grafana Database/Provisioning၊ Alertmanager Config/State နဲ့ TSDB Snapshot ကို Backup ယူပါ။ Running TSDB ကို ရိုးရိုး File Copy ကူးရုံနဲ့ Consistent Backup ဖြစ်မယ်လို့ မယူဆပါနဲ့။ Snapshot API သုံးရင် Admin API ကို လုံခြုံတဲ့ Maintenance Window အတွင်းသာ ဖွင့်ပါ။

Isolated VM မှာ Compatible Version နဲ့ Restore စမ်းပြီး History၊ Dashboard နဲ့ Notification ပြန်ရမရ စစ်ပါ။ RPO/RTO ကို System Owner နဲ့ သတ်မှတ်ပါ။ Object Storage Replication ရှိတာနဲ့ Restore Test လုပ်စရာ မလိုတော့တာ မဟုတ်ပါဘူး။

## 7. Monitoring System ကိုယ်တိုင် စောင့်ကြည့်ခြင်း

```promql
prometheus_tsdb_head_series
rate(prometheus_tsdb_head_samples_appended_total[5m])
increase(prometheus_rule_evaluation_failures_total[5m])
prometheus_remote_storage_samples_pending
```

Disk၊ Scrape Latency၊ Alertmanager Notification Failure နဲ့ External Heartbeat ကိုလည်း စောင့်ကြည့်ပါ။ Prometheus တစ်ခုလုံး Down ဖြစ်တာကို သီးခြား Monitoring Platform က သိနိုင်အောင် ထားပါ။

## 8. Production မတင်ခင် စမ်းသပ်ရန်

Prometheus Replica တစ်လုံး Down၊ Alertmanager Peer တစ်လုံး Down၊ Object Store မရခြင်း၊ TLS Expiry၊ Remote Write Backlog နဲ့ Backup Restore တို့ကို Lab မှာ စမ်းပါ။ ပြန်ကောင်းတဲ့အချိန်နဲ့ Data Gap ကို တိုင်းပါ။

အစပိုင်း Resource Proposal အနေနဲ့ Prometheus VM နှစ်လုံး (4 vCPU၊ 16 GiB RAM စီ)၊ Alertmanager နှစ်လုံး၊ လိုအပ်ရင် Grafana/Query နှစ်လုံးစီ၊ Exporter Pool နဲ့ Object Storage ထားနိုင်ပါတယ်။ လက်တွေ့ Workload မတိုင်းရသေးလို့ Final Sizing မဟုတ်ပါဘူး။ Failure Test မအောင်မြင်သေးရင် HA ပြည့်စုံပြီလို့ မသတ်မှတ်သင့်ပါဘူး။

## 9. Federation နမူနာ Config

[federation.yml](./federation.yml) ထဲက Job ကို Central Prometheus မှာ ထည့်ပါ။ Local Prometheus တွေမှာ site Label ကို သီးခြား သတ်မှတ်ထားဖို့ လိုပါတယ်။ /federate ကို Private Network ကသာ ခေါ်နိုင်ပါစေ။ Central မှာ sum by(site)(up) စမ်းပြီး Site အလိုက် Data ခွဲနိုင်မနိုင် စစ်ပါ။

## 10. HA Lab ကို Thanos Query နဲ့ စမ်းခြင်း

သီးခြား MON-A/MON-B VM နှစ်လုံးကို Phase 02 အတိုင်း တင်ပါ။ Target Job အတူတူ၊ cluster Label တူတူ၊ replica Label သီးခြားထားပါ။ [ha-config.yml](./ha-config.yml) ကို အခြေခံပြီး Alertmanager IP နှစ်လုံးပြောင်းပါ။ Native Web UI ကို Loopback သာ Bind ထားနိုင်ပါတယ်။

Thanos Release Archive ကို amd64 အတွက် ရွေးပြီး Checksum စစ်ပါ။ Sidecar နဲ့ Query Binary ကို Service Account နဲ့ Run ပါ။ Object Storage မပါသေးတဲ့ Query-only HA Lab အတွက် Sidecar ကို MON-A/MON-B နှစ်လုံးစလုံးမှာ အောက်ပါအတိုင်း စမ်းပါ။ gRPC Port 10901 ကို Query IP ကသာ ခေါ်နိုင်အောင် ACL ချပါ။
```bash
./thanos sidecar --prometheus.url=http://127.0.0.1:9090 --grpc-address=0.0.0.0:10901 --http-address=127.0.0.1:10902
```

Query VM မှာ MON-A/B IP အစားထိုးပြီး Run ပါ။
```bash
./thanos query --http-address=127.0.0.1:10902 --endpoint=192.0.2.51:10901 --endpoint=192.0.2.52:10901 --query.replica-label=replica
curl -fsSG http://127.0.0.1:10902/api/v1/query --data-urlencode 'query=up'
```

Grafana Data Source ကို Query Endpoint ဆီ ပြောင်းပါ။ Query VM နဲ့ Grafana သီးခြားဆို TLS/ACL နဲ့ Private Listener ထည့်ပါ။ MON-A ရပ်တဲ့အခါ MON-B က ဆက် Scrape နိုင်တာကို စစ်ပါ။ Flag တွေကို သုံးမယ့် Thanos Version ရဲ့ --help နဲ့ အရင်စစ်ပါ။

## 11. Object Storage ထည့်ခြင်း

S3-compatible Bucket ရှိပြီးသားလို့ ယူဆထားပါတယ်။ [objstore.example.yml](./objstore.example.yml) ကို Protected Location မှာ ကူးပြီး Bucket၊ Endpoint၊ Credentials ပြောင်းပါ။ Sidecar Upload အတွက် Prometheus min/max block duration ကို 2h တူအောင်ထားပြီး မူရင်း TSDB Path ကို Sidecar က ဖတ်နိုင်အောင် Permission သတ်မှတ်ပါ။ Sidecar ကို အောက်ပါ Flag တွေ ထပ်ထည့်ပါ။
```bash
./thanos sidecar --prometheus.url=http://127.0.0.1:9090 --tsdb.path=/var/lib/prometheus --objstore.config-file=/etc/thanos/objstore.yml --grpc-address=0.0.0.0:10901 --http-address=127.0.0.1:10902
```

Store VM မှာ Store Gateway၊ Compactor VM မှာ Compactor တင်ပါ။ Data Directory နဲ့ Bucket Access Role ကို သီးခြားထားပါ။
```bash
./thanos store --data-dir=/var/lib/thanos/store --objstore.config-file=/etc/thanos/objstore.yml --grpc-address=0.0.0.0:10901 --http-address=127.0.0.1:10902
./thanos compact --data-dir=/var/lib/thanos/compact --objstore.config-file=/etc/thanos/objstore.yml --wait --http-address=127.0.0.1:10902
```

Command နှစ်ခုကို VM သီးခြားမှာ Run ဖို့ ရည်ရွယ်ပါတယ်။ Query မှာ Store Gateway gRPC Endpoint ထပ်ထည့်ပါ။ Sidecar Upload အောင်မြင်ကြောင်း Log နဲ့ Bucket Object စစ်ပါ။ Retention Policy နဲ့ Compactor Delete Permission ကို အတည်ပြုပြီးမှ Production ထည့်ပါ။ Bucket Provisioning၊ IAM နဲ့ CA Trust က ကိုယ့် Storage Provider အလိုက် ပြောင်းရပါမယ်။

## 12. TLS၊ Basic Auth နဲ့ Restore Test

Internal CA ရှိပြီးသားဆို Certificate SAN က Prometheus Hostname နဲ့ ကိုက်ညီရပါမယ်။ Lab Basic Auth Hash ကို htpasswd နဲ့ ထုတ်နိုင်ပါတယ်။
```bash
sudo apt install -y apache2-utils
htpasswd -nBC 12 monitoring-admin
# Password ကို interactive ဖြင့် ထည့်ပြီး ထွက်လာတဲ့ bcrypt hash ကို web.yml မှာ ထည့်ပါ။
sudo /opt/prometheus/current/promtool check web-config /etc/prometheus/web.yml
```

Systemd Unit မှာ --web.config.file=/etc/prometheus/web.yml ထပ်ထည့်ပြီး Restart လုပ်ပါ။ Self-scrape Job နဲ့ Grafana Data Source တို့ကို HTTPS၊ CA နဲ့ Auth ကိုက်ညီအောင် ပြောင်းဖို့ မမေ့ပါနဲ့။

Restore Test အတွက် Lab VM သီးခြားထားပါ။ Config Backup၊ TSDB Snapshot နဲ့ Grafana Database Backup ကို ပြန်တင်ပြီး Service မစခင် Owner/Permission စစ်ပါ။ Prometheus Snapshot API က Admin API ဖွင့်ထားမှ ရပါတယ်။ Cold Backup အတွက် Lab Prometheus ရပ်ပြီး Data Directory ကို Consistent အနေအထားနဲ့ ကူးနိုင်ပါတယ်။ Production မှာ Downtime Approval လိုပါတယ်။

## 13. Firewall Matrix

| Source | Destination | Port | အသုံးပြုမှု |
| --- | --- | --- | --- |
| Operations | Reverse Proxy | TCP 443 | UI |
| Grafana | Prometheus / Query | TCP 9090 / 10902 | Query |
| Prometheus | Node / Blackbox / SNMP | TCP 9100 / 9115 / 9116 | Scrape |
| SNMP Exporter | Network devices | UDP 161 | SNMP |
| Prometheus | Alertmanager | TCP 9093 | Alert |
| Alertmanager peer | Alertmanager peer | TCP/UDP 9094 | Gossip |
| Thanos Query | Sidecar / Store | TCP 10901 | StoreAPI |
| Sidecar / Store / Compactor | Object Storage | TCP 443 (သို့ သတ်မှတ် Port) | Blocks |

Port တွေက Default/နမူနာ ဖြစ်ပါတယ်။ TLS၊ DNS နဲ့ NTP Traffic ကိုလည်း မိမိ Network Policy အလိုက် ထည့်သွင်းပါ။

ကိုးကားရန်: https://prometheus.io/docs/prometheus/latest/storage/ · https://prometheus.io/docs/operating/security/ · https://thanos.io/tip/components/sidecar.md/


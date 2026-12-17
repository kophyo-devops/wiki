# Phase 09 — Production Architecture

[မာတိကာသို့](../README.md)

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

ကိုးကားရန်: https://prometheus.io/docs/prometheus/latest/storage/ · https://prometheus.io/docs/operating/security/ · https://thanos.io/tip/components/sidecar.md/

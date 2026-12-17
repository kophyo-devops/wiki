# Phase 08 — Kubernetes Monitoring

[မာတိကာသို့](../README.md)

<img src="../assets/kubernetes-flow.svg" alt="kubernetes flow" width="960" />

## 1. Kubernetes မှာ ဘာကွာသလဲ

Pod IP တွေက Restart နဲ့ Scaling ကြောင့် ပြောင်းနိုင်ပါတယ်။ Static Target List ကို အမြဲလိုက်ပြင်မယ့်အစား Service Discovery သုံးရပါတယ်။

| Component | လုပ်ပေးတဲ့အရာ |
| --- | --- |
| Prometheus Operator | Prometheus၊ Alertmanager နဲ့ Monitoring CRD တွေ စီမံပေးသည် |
| Node Exporter | Node ရဲ့ OS Metrics ထုတ်ပေးသည် |
| kubelet / cAdvisor | Container Resource Metrics ထုတ်ပေးသည် |
| kube-state-metrics | Kubernetes Object အခြေအနေကို ထုတ်ပေးသည် |
| ServiceMonitor | Service အလိုက် Scrape Target ရှာပေးသည် |
| PodMonitor | Pod အလိုက် Scrape Target ရှာပေးသည် |
| PrometheusRule | Alerting / Recording Rules သတ်မှတ်သည် |

Metrics Server က kubectl top နဲ့ HPA Resource Metrics အတွက် ဖြစ်ပါတယ်။ Prometheus နဲ့ အလုပ်တူတာ မဟုတ်ပါဘူး။

## 2. Helm နဲ့ တင်ခြင်း

Lab Cluster မှာ ရှိနေကြောင်း Context စစ်ပြီးမှ ဆက်လုပ်ပါ။

```bash
kubectl config current-context
kubectl get nodes
kubectl get storageclass
helm version
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm search repo prometheus-community/kube-prometheus-stack --versions
```

Cluster နဲ့ ကိုက်ညီတဲ့ Chart Version ရွေးပါ။ helm show values နဲ့ CRD Upgrade Instructions စစ်ပါ။ [values.yaml](./values.yaml) ထဲက PVC Size၊ StorageClass နဲ့ Resource Request တွေကို လိုအပ်သလို ပြင်ပါ။

```bash
read -rp 'Chart version: ' CHART_VERSION
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace --version "$CHART_VERSION" -f values.yaml
kubectl get pods,pvc,svc -n monitoring
kubectl get prometheus,alertmanager -n monitoring
```

PVC Pending ဆို StorageClass နဲ့ Provisioner ကို စစ်ပါ။ Service Name ကို kubectl get svc -n monitoring နဲ့ ရှာပြီး Port Forward လုပ်ပါ။ Grafana နဲ့ Prometheus ကို Authentication မရှိဘဲ Public မဖွင့်ပါနဲ့။

## 3. ServiceMonitor

[service-monitor.yaml](./service-monitor.yaml) က default Namespace မှာ app=demo-api Label နဲ့ Port 4000 ရှိတဲ့ Application Pod ကို နမူနာထားပါတယ်။ Deployment ရှိပြီးသားဖြစ်ကြောင်း စစ်ပြီးမှ Apply လုပ်ပါ။

```bash
kubectl apply -f service-monitor.yaml
kubectl get servicemonitor -A
```

Service Selector က Pod Label ကို ရွေးပါတယ်။ ServiceMonitor Selector က Service Label ကို ရွေးပါတယ်။ endpoints.port က Service Port ရဲ့ Name ဖြစ်ပြီး Port Number မဟုတ်ပါဘူး။ Prometheus CR ထဲက serviceMonitorSelector နဲ့ namespace selector က ဒီ ServiceMonitor ကို ရွေးနိုင်ဖို့ လိုပါတယ်။ release=monitoring Label က Chart Configuration ပေါ် မူတည်ပါတယ်။

PodMonitor ဆို Service မရှိလည်း Pod နဲ့ Named Container Port ကို တိုက်ရိုက် ရွေးနိုင်ပါတယ်။

## 4. အသုံးများတဲ့ Query

```promql
sum by(namespace,pod)(rate(container_cpu_usage_seconds_total{container!="",container!="POD"}[5m]))
```

ဒါက Pod အလိုက် CPU Cores အသုံးပြုမှုပါ။

```promql
sum by(namespace,pod)(container_memory_working_set_bytes{container!="",container!="POD"})/1024/1024
sum by(namespace,pod)(increase(kube_pod_container_status_restarts_total[1h]))
sum by(namespace)(kube_pod_status_phase{phase="Pending"}==1)
100*kubelet_volume_stats_used_bytes/kubelet_volume_stats_capacity_bytes
```

အစဉ်လိုက် Memory MiB၊ Restart Count၊ Pending Pods နဲ့ PVC Usage ကို ပြပါတယ်။ Duplicate Scrape ဖြစ်နေလား၊ Label Matching မှန်လား စစ်ပါ။

## 5. Alert နဲ့ Autoscaling

[prometheus-rule.yaml](./prometheus-rule.yaml) ကို Apply လုပ်ပြီး Prometheus Rule Selection မှန်မမှန် စစ်ပါ။

```bash
kubectl apply -f prometheus-rule.yaml
kubectl get prometheusrule -n monitoring
```

Custom Metrics အခြေခံ Scaling လုပ်ချင်ရင် KEDA သို့မဟုတ် Prometheus Adapter သုံးနိုင်ပါတယ်။ Prometheus တင်ထားရုံနဲ့ Pod အလိုအလျောက် မတိုးပါဘူး။ Max Replicas၊ Cooldown၊ CPU/RAM Request နဲ့ Load Test ကို သေချာ သတ်မှတ်ပါ။

## 6. Production အတွက် ပြင်ဆင်ခြင်း

Dedicated Namespace၊ RBAC၊ NetworkPolicy၊ Persistent Volume၊ Anti-affinity၊ Resource Sizing နဲ့ Secret Management ထည့်ပါ။ Helm Values နဲ့ Custom Resources ကို GitOps နဲ့ စီမံနိုင်ပါတယ်။ Default Alert တွေကို အကြောင်းပြချက်မရှိဘဲ မပိတ်ပါနဲ့။ Helm Rollback လုပ်တာနဲ့ CRD အဟောင်း ပြန်ရမယ်လို့ မယူဆပါနဲ့။

Lab မှာ Application Replica တိုးတာ၊ Node Drain လုပ်တာ၊ Monitoring Pod Restart ဖြစ်တာကို စမ်းပြီး Metrics Collection ပြန်ရမရ စစ်ပါ။

## 7. Application ကို Cluster ထဲ ထည့်ပြီး Scrape စမ်းခြင်း

[demo-deployment.yaml](./demo-deployment.yaml) မှာ Phase 07 Express App ကို Image Build လုပ်ထားပြီးသား ဖြစ်ဖို့လိုပါတယ်။ [Dockerfile](../07-application-monitoring/Dockerfile) ကို Phase 07 Folder ထဲမှာ Build လုပ်ပါ။ Cluster Node တွေ Pull လုပ်နိုင်တဲ့ Registry Tag သုံးပါ။ Docker Desktop Lab ဆို Local Image Availability ကို သီးခြားစစ်ပါ။
```bash
docker build -t registry.example.invalid/lab/demo-api:1.0.0 ../07-application-monitoring
# registry.example.invalid ကို တကယ်သုံးခွင့်ရှိတဲ့ Registry နဲ့ ပြောင်းပါ။
docker push registry.example.invalid/lab/demo-api:1.0.0
# demo-deployment.yaml ထဲက image ကို အဲဒီ Tag နဲ့ ပြောင်းပါ။
kubectl apply -f demo-deployment.yaml
kubectl rollout status deployment/demo-api -n default
kubectl apply -f service-monitor.yaml
kubectl get endpointslices -n default -l kubernetes.io/service-name=demo-api
```

Prometheus UI ကို Port Forward လုပ်ပြီး /targets ကြည့်ပါ။ Service Name ကို kubectl get svc -n monitoring နဲ့ ရှာပါ။
```bash
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090
```

Target ပေါ်လာပြီး up=1 ဖြစ်ရပါမယ်။ Cluster ထဲမှာ Application Label တူတဲ့ Pod နှစ်ခု ဖြစ်အောင် scale လုပ်ပြီး Target အရေအတွက် တိုးလာလား စစ်ပါ။
```bash
kubectl scale deployment/demo-api --replicas=2
kubectl get pods -l app=demo-api -o wide
kubectl -n monitoring get prometheus -o yaml
kubectl -n monitoring get servicemonitor demo-api -o yaml
```

## 8. PodMonitor နှင့် Grafana

[pod-monitor.yaml](./pod-monitor.yaml) က Pod ပေါ်က metrics Named Port ကို တိုက်ရိုက် ရွေးပါတယ်။ ServiceMonitor နဲ့ တူညီတဲ့ Pod ကို တစ်ပြိုင်နက် Scrape မလုပ်မိအောင် Lab မှာ ServiceMonitor ဖယ်ပြီးမှ စမ်းပါ။ Grafana Access အတွက် Service Name စစ်ပြီး Port Forward လုပ်ပါ။
```bash
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
# သီးခြား terminal မှာ initial admin password ရယူပါ။
kubectl -n monitoring get secret monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

Default Kubernetes Dashboards မှာ Namespace၊ Node၊ Pod အလိုက် Filter စမ်းပါ။ Password ကို Screen Share သို့မဟုတ် Git မှာ မထည့်ပါနဲ့။

## 9. Troubleshooting အစဉ်

```bash
kubectl -n monitoring get pods
kubectl -n monitoring get events --sort-by=.lastTimestamp
kubectl -n monitoring get pvc
kubectl -n default describe svc demo-api
kubectl -n default get pods -l app=demo-api
kubectl -n monitoring get prometheusrule
```

Target မပေါ်ရင် Service Selector → EndpointSlice → ServiceMonitor Label → Prometheus Selector → NetworkPolicy အစဉ်လိုက် စစ်ပါ။ Pod Pending ဆို Event ထဲ Scheduling/Storage အကြောင်းရင်းကို ဖတ်ပါ။

ကိုးကားရန်: https://prometheus-operator.dev/docs/developer/getting-started/ · https://github.com/prometheus-community/helm-charts


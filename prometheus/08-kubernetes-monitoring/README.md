# Phase 08 — Kubernetes monitoring

[Learning index](../README.md)

## Components
Operator reconciles Prometheus, Alertmanager and monitoring CRDs; node exporter supplies OS metrics; kubelet/cAdvisor supplies container metrics; kube-state-metrics exposes object state; Metrics Server is separate and serves resource metrics for kubectl top/HPA. ServiceMonitor selects Services, PodMonitor selects Pods, PrometheusRule supplies rules.

## Deployment
Check kubectl config current-context, get nodes, storageclass, helm version. Use lab cluster only. Add repo helm repo add prometheus-community https://prometheus-community.github.io/helm-charts; helm repo update; helm search repo prometheus-community/kube-prometheus-stack --versions. Pin a chart version compatible with cluster; inspect helm show values and CRD upgrade instructions. helm upgrade --install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace --version "$CHART_VERSION" -f values.yaml. Check pods, PVCs, services and CRs. If PVC Pending check StorageClass and provisioner. Use port-forward service names discovered with kubectl get svc -n monitoring; never expose admin UI unauthenticated.

## Discovery
Companion service-monitor.yaml assumes existing app Pods labeled app=demo-api in default namespace and port 4000. Apply only after verifying deployment and namespace. Service selector matches pod labels; ServiceMonitor selector matches Service metadata labels; endpoint port matches Service port NAME. Prometheus selector and namespace selector must select the ServiceMonitor (release=monitoring is chart-specific). Inspect Prometheus CR, targets and operator logs if missing.

## Queries
CPU cores: sum by(namespace,pod)(rate(container_cpu_usage_seconds_total{container!="",container!="POD"}[5m])). Memory MiB: sum by(namespace,pod)(container_memory_working_set_bytes{container!="",container!="POD"})/1024/1024. Restarts: sum by(namespace,pod)(increase(kube_pod_container_status_restarts_total[1h])). Pending: sum by(namespace)(kube_pod_status_phase{phase="Pending"}==1). PVC usage: 100*kubelet_volume_stats_used_bytes/kubelet_volume_stats_capacity_bytes. Check duplicate scrapes and label matching.

## Rules and autoscaling
Apply companion prometheus-rule.yaml; validate selection and alerts. KEDA or Prometheus Adapter can expose custom metrics to scaling controllers. Prometheus alone does not scale pods. Set max replicas, cooldown, CPU/memory requests and load test to prevent runaway scaling. For HPA resource metrics install Metrics Server separately.

## Production
Use dedicated namespace, RBAC, NetworkPolicies, storage retention, persistent volumes, anti-affinity, resource sizing, secret management and GitOps. Review chart default alerts and disable only with documented reason. Plan CRD upgrades separately; helm rollback does not necessarily revert CRDs. Test node drain and monitor failure recovery. Reference: https://prometheus-operator.dev/docs/developer/getting-started/ · https://github.com/prometheus-community/helm-charts

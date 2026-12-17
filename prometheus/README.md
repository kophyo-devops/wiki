![Prometheus logo](../assets/project-logos/prometheus.svg)

# Prometheus — လေ့လာရန်နှင့် အသုံးပြုရန် လမ်းညွှန်

Prometheus ကို အခြေခံကနေ Production Environment မှာ အသုံးပြုနိုင်တဲ့အထိ အဆင့်လိုက် လေ့လာနိုင်ဖို့ ဒီစာစုကို ပြုစုထားပါတယ်။ အစပိုင်းမှာ Ubuntu VM တွေနဲ့ စမ်းပြီး Kubernetes အပိုင်းကို နောက်မှ ဆက်သွားပါမယ်။

<img src="./assets/architecture.svg" alt="Prometheus architecture" width="960" />

ပုံတွေက ဒီ repo ထဲမှာပဲ သိမ်းထားတဲ့ Diagram နဲ့ နမူနာ UI တွေဖြစ်ပါတယ်။ Live Screenshot မဟုတ်ပါဘူး။ Guide တစ်ခုစီမှာ Command၊ Configuration နဲ့ စမ်းသပ်ပုံတွေ ပါပါတယ်။ External Link တွေက Version၊ Vendor Compatibility နဲ့ နောက်ထပ်အချက်အလက် ပြန်စစ်ဖို့ ထားတာပါ။

## မာတိကာ (Table of Contents)

| အပိုင်း | လေ့လာရမည့်အကြောင်းအရာ |
| --- | --- |
| [Phase 01](./01-fundamentals/README.md) | Prometheus အခြေခံ၊ Metrics နှင့် TSDB |
| [Phase 02](./02-installation/README.md) | Installation နှင့် Configuration |
| [Phase 03](./03-infrastructure-monitoring/README.md) | Server၊ Network နှင့် Service Monitoring |
| [Phase 04](./04-promql/README.md) | PromQL ရေးသားနည်း |
| [Phase 05](./05-grafana/README.md) | Grafana Dashboard တည်ဆောက်နည်း |
| [Phase 06](./06-alerting/README.md) | Alert Rules၊ Alertmanager နှင့် Incident Response |
| [Phase 07](./07-application-monitoring/README.md) | Application နှင့် Database Monitoring |
| [Phase 08](./08-kubernetes-monitoring/README.md) | Kubernetes Monitoring |
| [Phase 09](./09-production-architecture/README.md) | Production Architecture၊ HA၊ Security နှင့် DR |
| [Final Project](./final-project/README.md) | လက်တွေ့တည်ဆောက်ခြင်းနှင့် Acceptance Test |

တစ်နေ့ ၁ နာရီမှ ၂ နာရီလောက် လေ့လာနိုင်ရင် ရှစ်ပတ်ခန့်နဲ့ အပိုင်းအားလုံးကို စမ်းသပ်ကြည့်နိုင်ပါမယ်။ အပိုင်းတစ်ခုစီမှာ Configuration ရေးတာ၊ Service စစ်တာ၊ ပြဿနာတစ်ခုကို Lab မှာ တမင်ဖန်တီးပြီး ပြန်ဖြေရှင်းတာအထိ လုပ်ကြည့်ပါ။

နမူနာ IP တွေက RFC 5737 အရ Documentation အတွက် သတ်မှတ်ထားတဲ့ IP တွေပါ။ ကိုယ့် Lab ရဲ့ IP နဲ့ အစားထိုးရပါမယ်။ Software Version ကို Official Release ကနေ ရွေးပြီး Checksum စစ်ပါ။ ပါဝင်တဲ့ Configuration တွေကို လက်တွေ့ Server ပေါ်မှာ စမ်းသပ်ထားတာ မဟုတ်သေးပါဘူး။

[Repository မာတိကာ](../Readme.md)

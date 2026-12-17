![etcd representative icon](../assets/project-icons/server-header.svg)

# Guided note

etcd distributed key-value store အတွက် cluster design၊ OS preparation၊ installation နှင့် configuration လမ်းညွှန်။

service implementation ပြုလုပ်ရာတွင် အဆင်ပြေစေရန်အတွက် guided folder ထဲတွင် step by step process များကို ဖတ်၍ ပြုလုပ်ပါ။

## မာတိကာ (Table of Contents)


<img src="../assets/guide-diagrams/etcd-quorum.svg" alt="etcd three-member cluster — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://etcd.io/docs/)

- [Design and Planning](./guided/1.%20design_plan.md#design-and-planning)
- [OS Preparation](./guided/2.%20os_preparation.md#os-preparation)
  - [Name resolution](./guided/2.%20os_preparation.md#name-resolution)
  - [Network Test](./guided/2.%20os_preparation.md#network-test)
  - [Check etcd Version](./guided/2.%20os_preparation.md#check-etcd-version)
- [Installation](./guided/3.%20installation.md#etcd-install)
- [Configuration](./guided/4.%20configuration.md#configuration)
  - [Version Verify](./guided/4.%20configuration.md#version-verify)
  - [etcd System User](./guided/4.%20configuration.md#etcd-system-user)
  - [Directories](./guided/4.%20configuration.md#directories)
  - [ETCD01 Configuration](./guided/4.%20configuration.md#etcd01-configuration)
  - [ETCD02 Configuration](./guided/4.%20configuration.md#etcd02-configuration)
  - [ETCD03 Configuration](./guided/4.%20configuration.md#etcd03-configuration)
  - [အရမ်းအရေးကြီးတဲ့ initial-cluster](./guided/4.%20configuration.md#အရမ်းအရေးကြီးတဲ့-initial-cluster)
  - [Config Permission](./guided/4.%20configuration.md#config-permission)
  - [systemd Service](./guided/4.%20configuration.md#systemd-service)
  - [Firewall](./guided/4.%20configuration.md#firewall)
  - [Ports လွတ်မလွတ် စစ်ဆေးပါမယ်။](./guided/4.%20configuration.md#ports-လွတ်မလွတ်-စစ်ဆေးပါမယ်)
  - [Enable service](./guided/4.%20configuration.md#enable-service)
  - [Service Status](./guided/4.%20configuration.md#service-status)
  - [Check log](./guided/4.%20configuration.md#check-log)
  - [Cluster Health](./guided/4.%20configuration.md#cluster-health)
  - [Cluster Status](./guided/4.%20configuration.md#cluster-status)
  - [Member List](./guided/4.%20configuration.md#member-list)
  - [Actual Write/Read Test](./guided/4.%20configuration.md#actual-writeread-test)
  - [DB nodes ကနေ Connectivity Test](./guided/4.%20configuration.md#db-nodes-ကနေ-connectivity-test)
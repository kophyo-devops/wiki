![Chrony representative icon](../assets/project-icons/clock-header.svg)

# NTP ( Network Time Protol ) 

Network Time Protocol ကို Infra ရဲ့ Requirement အရ အမျိုးမျိုးသော os များနှင့် အမျိုးမျိုးသော package များကို Requirement အပေါ်မူတည်၍ best pratice ဖြစ်သည်ကို ရွေးချယ်၍ အသုံးပြုကြသည်။ ကျွန်တော်တို့ Infrastructure မှာတော့ Ubuntu OS ပေါ်မှာ Chrony Package ကို တင်၍ အသုံးပြုသွားမည် ဖြစ်ပါသည်။

## မာတိကာ (Table of Contents)


<img src="../assets/guide-diagrams/chrony-ntp.svg" alt="Chrony time synchronization — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://chrony-project.org/documentation.html)

1. [NTP Server Installation](./server/installation.md)
2. [NTP Server Configuration](./server/configuration.md)
3. [NTP Client Installation](./client/installation.md)
4. [NTP Client Configuration](./client/configuration.md)


NTP နမူနာ Design ဖြစ်ပါတယ် - 

```mermaid
graph TD
    EXT[("External NTP Pool\n(time.google.com)")]
    
    subgraph "Datacenter Infrastructure"
        NTPSRV["NTP Master Server\n(Stratum 2)\nIP: x.x.x.x/x"]
        
        APP["App Servers"]
        DB["Database Servers"]
        INFRA["Network Devices"]
    end

    EXT -- "Sync Time (UDP 123)" --> NTPSRV
    NTPSRV -.-> APP
    NTPSRV -.-> DB
    NTPSRV -.-> INFRA

```
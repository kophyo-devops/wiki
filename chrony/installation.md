# NTP Topology

>Chrony NTP Server
10.2.12.11
>>Clients
10.2.12.8
10.2.12.9
10.2.12.10
>

```mermaid
graph TD
    A[NTP Server: 10.2.12.11] -->|10.2.12.8| B[NTP Client]
    A -->|10.2.12.9| C[NTP Client]
    A -->|10.2.12.10| D[NTP Client]
```

## Chrony NTP Server Installation

NTP Server ဖြစ်မယ့် VM မှာ -

```command
sudo apt update -y
sudo apt upgrade -y
sudo apt install chrony -y
```

Version စစ်ပါ။

```command
chronyd --version
```

Service status စစ်ပါ။

```command
sudo systemctl status chrony
```

အကယ်၍ မ run သေးပါက - 

```command
sudo systemctl enable --now chrony
```

## 2. NTP Server Timezone သတ်မှတ်ခြင်း
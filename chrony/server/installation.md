[ <- Back to Menu](../Readme.md)

# NTP Topology

```mermaid
graph TD
    Server["NTP Server (10.2.12.11)"] --> Client1["Client (10.2.12.8)"]
    Server --> Client2["Client (10.2.12.9)"]
    Server --> Client3["Client (10.2.12.10)"]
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

Myanmar timezone သုံးမယ်ဆိုရင်-

```command
sudo timedatectl set-timezone Asia/Yangon
```
Myanmar timezone ဟုတ်/မဟုတ် စစ်ဆေးပါ - 

```command
timedatectl
```

Example:
>Time zone: Asia/Yangon (+0630)</br>
System clock synchronized: yes</br>
NTP service: active</br>
>
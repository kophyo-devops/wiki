[ <- Back to NTP Menu](../Readme.md)

# Chrony Client Installation

Client VM တစ်ခုချင်းမှာ - 

```command
sudo apt update
sudo apt install chrony -y
```

Service:
```command
sudo systemctl enable --now chrony
```

## Client Timezone သတ်မှတ်ခြင်း

Client Timezone သတ်မှတ်ခြင် -

```command
sudo timedatectl set-timezone Asia/Yangon
```

စစ်ဆေးပါ။

```command
timedatectl
```

[ NTP Client Configuration ](configuration.md)
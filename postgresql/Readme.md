## DB node ၃ လုံး Common Preparation

အောက်က command တွေကို DB01, DB02, DB03 သုံးလုံးလုံး မှာလုပ်ပါမယ် -

Hostname verify

```bash
hostname verify
```

DB1 မှာ - 

```bash
coobs-db-01
10.2.12.8/27
```

DB2 မှာ - 

```bash
coobs-db-02
10.2.12.9/27
```

DB3 မှာ - 

```bash
coobs-db-03
10.2.12.10/27
```

Host name မှန်ကန်လို့ ပါတယ်။ အကယ်၍ မမှန်လျှင် -
DB1 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-01
```
DB2 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-02
```
DB3 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-03
```
အဲ့လို ပြင်ပါ။

## NTP / Time synchronization verify

NTP ကတော့ [chrony](../chrony/Readme.md) မှာ တစ်ချက် ကြည့်ပေးပါ။ 


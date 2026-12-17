# Docker ကို Ubuntu 24.04 LTS (Noble) မှာ Install လုပ်နည်း

> **Target:** Ubuntu 24.04 LTS (Noble)  
> **Installation method:** Official Docker APT repository  
> **Author:** Phyo Maung Maung

Ubuntu ရဲ့ default repository မှာပါတဲ့ Docker version က နောက်ကျနေတတ်လို့ ဒီ guide မှာ Docker ရဲ့ official APT repository ကို သုံးထားပါတယ်။ Docker Engine၊ CLI၊ Buildx နဲ့ Compose plugin တွေကို တစ်ခါတည်း install လုပ်နိုင်ပြီး နောက်ပိုင်း `apt upgrade` နဲ့ update လုပ်ရတာလည်း လွယ်ပါတယ်။

## Prerequisites

- Ubuntu 24.04 LTS တင်ထားတဲ့ Server သို့မဟုတ် VM
- `sudo` အသုံးပြုခွင့်ရှိတဲ့ user account
- Ubuntu နဲ့ Docker package repository တွေကို ချိတ်ဆက်နိုင်တဲ့ Internet access

OS version ကို အရင်စစ်ပါ။

```bash
cat /etc/os-release
```

`VERSION_ID="24.04"` နဲ့ `VERSION_CODENAME=noble` ဖြစ်ရပါမယ်။

> ရှိပြီးသား production server မှာ Docker သို့မဟုတ် containerd သုံးနေတယ်ဆိုရင် package conflict၊ running workload နဲ့ backup အခြေအနေကို အရင်စစ်ပါ။ Upgrade လုပ်မယ့်အချိန်ကိုလည်း သတ်မှတ်ထားပါ။

## 1. System Update

Package list ကို update လုပ်ပြီး ရှိပြီးသား package တွေကို upgrade လုပ်ပါ။

```bash
sudo apt update
sudo apt upgrade -y
```

## 2. Install Required Packages

Docker repository နဲ့ GPG key ထည့်ဖို့ လိုတဲ့ package တွေကို install လုပ်ပါ။

```bash
sudo apt install ca-certificates curl gnupg -y
```

## 3. Add Docker GPG Key

Docker ရဲ့ GPG key ကို `/etc/apt/keyrings` ထဲမှာ သိမ်းပြီး APT က ဖတ်လို့ရအောင် permission ပေးပါ။

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

## 4. Add Docker APT Repository

Ubuntu codename ကို `/etc/os-release` ထဲက `VERSION_CODENAME` နဲ့ ယူထားလို့ `noble` ကို ကိုယ်တိုင် ရိုက်ထည့်ဖို့ မလိုပါဘူး။ Repository ထည့်ပြီးရင် package list ပြန် update လုပ်ပါ။

```bash
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo $VERSION_CODENAME) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
```

> Docker repository ကို အရင်က ထည့်ထားပြီးသားဆိုရင် `docker.list` သို့မဟုတ် `docker.sources` ရှိမရှိ စစ်ပါ။ Source တစ်ခုတည်းကို ထပ်မထည့်ပါနဲ့။ ဒီ guide မှာ မူရင်းဆောင်းပါးအတိုင်း `.list` format ကို သုံးထားပါတယ်။

## 5. Install Docker Engine & Compose

Docker Engine၊ CLI၊ containerd၊ Buildx နဲ့ Compose plugin တို့ကို တစ်ခါတည်း install လုပ်ပါ။

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
```

## 6. Check Docker Service Status

```bash
sudo systemctl status docker
```

`active (running)` ဖြစ်နေရပါမယ်။ Service မတက်ရင် log ကို ကြည့်ပြီး အကြောင်းရင်းရှာပါ။

```bash
sudo journalctl -u docker -n 100 --no-pager
```

## 7. Optional — Use Docker Without sudo

Command တိုင်းမှာ `sudo` မသုံးချင်ရင် လက်ရှိ user ကို `docker` group ထဲ ထည့်နိုင်ပါတယ်။

```bash
sudo usermod -aG docker $USER
```

Logout လုပ်ပြီး ပြန်ဝင်ပါ။ Terminal ထဲမှာပဲ ဆက်လုပ်ချင်ရင် `newgrp docker` သုံးလို့ရပါတယ်။

> `docker` group ထဲက user တွေမှာ root နဲ့ အလားတူ လုပ်ပိုင်ခွင့်ရှိပါတယ်။ Production server မှာ ယုံကြည်ရတဲ့ administrator တွေကိုသာ ဒီ permission ပေးပါ။

## 8. Test Installation

Docker နဲ့ Compose version ကို စစ်ပြီး `hello-world` container တစ်ခု run ကြည့်ပါ။

```bash
docker --version
docker compose version
docker run hello-world
```

`Hello from Docker!` ပြလာရင် Docker က image pull လုပ်ပြီး container run နိုင်ပြီ ဖြစ်ပါတယ်။ Step 7 ကို မလုပ်ထားရင် Docker daemon အသုံးပြုတဲ့ command တွေကို `sudo` နဲ့ run ပါ။

## Useful Commands

| Command | Description |
| --- | --- |
| `docker ps` | Running containers |
| `docker ps -a` | All containers |
| `docker images` | Image list |
| `docker stop <id>` | Stop a container |
| `docker rm <id>` | Remove a container |

## Operational Notes

- Docker install ပြီးရင် disk space နဲ့ firewall rules ကို စစ်ထားပါ။ Container port တွေ publish လုပ်တဲ့အခါ Docker ရဲ့ firewall behavior ကိုပါ ထည့်တွက်ပါ။
- Compose plugin အတွက် `docker compose` ကို သုံးပါ။ အရင်က standalone `docker-compose` command နဲ့ မရောပါနဲ့။
- `docker` group ထဲ ထည့်ပြီး permission မရသေးရင် logout/login ပြန်လုပ်ပါ၊ ဒါမှမဟုတ် `newgrp docker` သုံးပါ။

## References

- [Original article — Phyo Maung Maung](https://portfolio.phyomaungmaung.site/blog/docker-install-ubuntu-24-04-official-repo)
- [Docker Engine installation on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
- [Docker Linux post-installation](https://docs.docker.com/engine/install/linux-postinstall/)
- [Ubuntu installation guide index](../README.md)

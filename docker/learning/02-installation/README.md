[← Phase 01](../01-fundamentals/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 03](../03-containers/README.md) →

# Phase 02 · Installation & Configuration

Engine၊ Docker Desktop၊ Compose နဲ့ context မှန်မမှန် စစ်နိုင်မယ်။

## CLI ရှိရုံနဲ့ container တင်လို့ရပြီလား

`docker --version` က client ကို စစ်တယ်။ `docker version` က server ကိုပါ ဆက်သွယ်တယ်။ `docker context ls` ထဲက ကြယ်ပွင့်ဟာ ပုံမှန်သုံးမယ့် endpoint ပါ။ `DOCKER_HOST` နဲ့ `DOCKER_CONTEXT` သတ်မှတ်ထားရင် ရွေးထားတဲ့ endpoint ပြောင်းနိုင်တယ်။ Server အမည်ကိုပါ ပြန်စစ်ပါ။

## ၁။ ကိုယ့်စက်နဲ့ ကိုက်တဲ့နည်းကို ရွေးပါ

| စက် | တစ်ဆင့်ချင်း လုပ်ရန် |
| --- | --- |
| Windows 11 | [Docker Desktop + WSL 2](../../Installation%20and%20Configuration/window/README.md) |
| Ubuntu 24.04 LTS | [Engine + Compose](../../Installation%20and%20Configuration/ubuntu/24.04%20Lts/README.md) |
| Ubuntu 26.04 LTS | [APT repository နှင့် စစ်ဆေးနည်း](../../Installation%20and%20Configuration/ubuntu/26.04.1%20Lts/README.md) |

Docker run လို့ရပြီးသားဆိုရင် install အဆင့်ကို ကျော်ပါ။ Windows မှာ Docker Desktop ကို ဖွင့်ပြီး Linux containers ကို သုံးပါ။ PowerShell ကနေ စစ်ပါ။

```powershell
wsl --status
wsl -l -v
docker context ls
docker version
docker info --format '{{.Name}} / {{.OSType}}'
```

WSL Ubuntu သုံးမယ်ဆိုရင် Desktop Settings ထဲက WSL Integration မှာ သက်ဆိုင်ရာ distro ကို ဖွင့်ပါ။ အဲဒီ distro ထဲမှာ Engine ထပ်တင်မိရင် တစ်ခါတလေ shell နှစ်ခုမှာ container စာရင်း မတူဘဲ ဖြစ်တတ်တယ်။

Ubuntu VM မှာတော့ OS နဲ့ service ကို အောက်ပါအတိုင်းစစ်ပါ။ Docker Desktop ရဲ့ WSL distro မှာ ဒီ service command မလိုပါဘူး။

```bash
cat /etc/os-release
sudo systemctl is-active docker
sudo systemctl is-enabled docker
sudo journalctl -u docker -n 30 --no-pager
```

## ၂။ Engine၊ build နဲ့ Compose စစ်မယ်

```sh
docker context ls
docker version
docker info --format '{{.Name}} / {{.OSType}}'
docker buildx version
docker compose version
docker run --rm hello-world
```

`linux`၊ Client/Server version နှစ်ခုနဲ့ `Hello from Docker!` ရရမယ်။ `--rm` က process ပြီးသွားရင် container ကို ရှင်းတယ်။ Download လုပ်ထားတဲ့ image က ကျန်နေမယ်။

| လက္ခဏာ | စစ်ကြည့်ရန် |
| --- | --- |
| Client သာပေါ် | Desktop ဖွင့်ထားလား၊ context မှန်လား၊ VM မှာ daemon တက်လား |
| `permission denied` | Ubuntu မှာ `sudo docker info` နဲ့ နှိုင်းပါ။ Socket ကို လူတိုင်းရေးခွင့်မပေးပါနဲ့။ Docker group က root အဆင့်လုပ်ပိုင်ခွင့် ရနိုင်တယ် |
| `x509` / timeout | စက်အချိန်၊ DNS၊ proxy၊ registry CA chain ကို စစ်ပါ။ TLS စစ်ဆေးမှုကို ဆက်ထားပါ |
| `compose is not a docker command` | Ubuntu လမ်းညွှန်ထဲက `docker-compose-plugin` သို့မဟုတ် Desktop installation ကို ပြန်စစ်ပါ |

## ၃။ နောက် Lab တွေအတွက် Bash ပြင်မယ်

Ubuntu VM သို့မဟုတ် WSL Ubuntu ထဲမှာ လုပ်ပါ။ Script တွေအတွက် `docker info` ကို ယုံကြည်ရတဲ့ Lab account နဲ့ တိုက်ရိုက် run နိုင်ဖို့ လိုတယ်။ Windows ကနေ clone လုပ်ထားရင် LF line ending သုံးပါ။ Linux home အောက်မှာ clone လုပ်ရင် file permission အခက်အခဲ နည်းတယ်။

```bash
sudo apt update
sudo apt install -y git curl jq openssl ca-certificates util-linux
cd "$HOME"
git clone https://github.com/kophyo-devops/wiki.git
cd wiki
export LEARN="$PWD/docker/learning"
test -f "$LEARN/README.md" && echo 'Lab path OK'
docker compose up --help | grep -- --wait
```

အရင်က clone ပြီးသားဆိုရင် `git clone` အစား ကိုယ့် repo root ကို ဝင်ပါ။ Terminal အသစ်ဖွင့်ရင် အဲဒီ root မှာ `export LEARN="$PWD/docker/learning"` ပြန်သတ်မှတ်ပါ။ နောက်ပိုင်း command တွေက ဒီ folder ကို ညွှန်းတယ်။

## လေ့ကျင့်ခန်း

PowerShell နဲ့ WSL မှာ container အရေအတွက် မတူရင် အရင်ဆုံး ဘာကို နှိုင်းမလဲ။

<details><summary>အဖြေကြည့်ရန်</summary>

`docker context show`၊ `docker info --format '{{.ID}}'` နဲ့ `docker ps -a` ကို နှစ်ဖက်စလုံးမှာ ယှဉ်ကြည့်ပါ။ Context အမည်ကွဲပေမယ့် daemon တူနိုင်တယ်။ Daemon ID ကွဲရင် သီးခြားစက်နှစ်ခု ဆီရောက်နေတယ်။ Environment override နဲ့ WSL integration ကို စစ်ပါ။

</details>

အခုမှ install ပြီးရင် [ပထမဆုံး NGINX Lab](../01-fundamentals/README.md) ကို ပြန်လုပ်ပါ။

## ဆက်ဖတ်ရန်

[Ubuntu](https://docs.docker.com/engine/install/ubuntu/) · [Windows](https://docs.docker.com/desktop/setup/install/windows-install/) · [Linux permissions](https://docs.docker.com/engine/install/linux-postinstall/)

---

[← Phase 01](../01-fundamentals/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 03](../03-containers/README.md) →

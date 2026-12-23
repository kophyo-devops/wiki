[သင်ခန်းစာအားလုံး](../README.md) · [Phase 02](../02-installation/README.md) →

# Phase 01 · Docker Fundamentals & Architecture

Image တစ်ခုနဲ့ NGINX နှစ်ခု run ပြီး request ဘယ်ဆီရောက်လဲ ရှင်းပြနိုင်မယ်။

## NGINX နှစ်ခုအတွက် VM နှစ်လုံး လိုသလား

VMware မှာ template တစ်ခုကနေ VM အများကြီး ဖန်တီးနိုင်တယ်။ Docker မှာလည်း image တစ်ခုကနေ container အများကြီး ဖန်တီးနိုင်တယ်။ VM တစ်လုံးစီမှာ guest kernel ရှိတယ်။ Linux container တွေက Linux host ရဲ့ kernel ကို မျှသုံးတယ်။ Windows ပေါ်မှာ Docker Desktop က Linux container တွေအတွက် Linux ပတ်ဝန်းကျင်ကို စီမံပေးတယ်။

| အမည် | ဒီ Lab မှာ ဘာလုပ်ပေးလဲ |
| --- | --- |
| CLI | Terminal က `docker run` ကို Docker API ဆီ ပို့တယ် |
| Daemon | Image ရှာတယ်၊ network နဲ့ filesystem ပြင်ပြီး process စပေးတယ် |
| Registry | လိုအပ်တဲ့ image ကို download လုပ်ယူတဲ့ဆီ၊ ဥပမာ Docker Hub |
| Image | NGINX binary၊ library၊ default config နဲ့ စတင်မယ့် command ပါတဲ့ read-only အလွှာများ |
| Container | Image ကနေ ဖန်တီးထားတဲ့ instance ဖြစ်ပြီး ကိုယ်ပိုင် writable layer နဲ့ process ရှိတယ် |

```mermaid
flowchart TD
    CLI["Docker CLI"] --> D["Docker daemon"]
    D --> Q{"Image ရှိလား"}
    Q -->|No| R["Registry"]
    R --> I["nginx:alpine"]
    Q -->|Yes| I
    I --> A["web-a · port 80"]
    I --> B["web-b · port 80"]
    H1["Host 18081"] --> A
    H2["Host 18082"] --> B
```

## Lab · တစ်ခုကို ရပ်လိုက်ရင် ကျန်တစ်ခု ဘာဖြစ်မလဲ

PowerShell သို့မဟုတ် Bash မှာ စပါ။ `docker version` က Server ကိုပါ မပြရင် [Phase 02](../02-installation/README.md) အရင်လုပ်ပါ။ `docker context show` မှာ ကိုယ့် Lab engine ကိုပဲ ချိတ်ထားကြောင်း စစ်ပါ။

```sh
docker version
docker context show
docker ps -a
docker pull nginx:alpine
docker image ls nginx
```

`web-a` နဲ့ `web-b` နာမည်တွေ အသုံးပြုနေပြီးသားဆိုရင် အောက်က command အားလုံးမှာ နာမည်အသစ်သုံးပါ။ အရင် Lab ကိုပဲ ဆက်လုပ်တာဆိုရင် `docker start` နဲ့ ပြန်ဖွင့်နိုင်တယ်။

```sh
docker run -d --name web-a -p 127.0.0.1:18081:80 nginx:alpine
docker run -d --name web-b -p 127.0.0.1:18082:80 nginx:alpine
docker ps
docker port web-a
```

`-d` က background မှာ run ခိုင်းတာ။ `-p IP:host-port:container-port` ဆိုတာ host ရဲ့ ဘယ်လိပ်စာနဲ့ port က ဝင်လာရင် container ဘက်က ဘယ် port ဆီ ပို့ပေးမလဲဆိုတာ သတ်မှတ်တာပါ။ `127.0.0.1` ထည့်ထားလို့ lab စက်ပေါ်ကနေ စမ်းပါ။

Browser မှာ `http://127.0.0.1:18081` နဲ့ `http://127.0.0.1:18082` ကို ဖွင့်ပါ။ Ubuntu Server ဆိုရင် `curl -I http://127.0.0.1:18081` နဲ့ `18082` ကို တစ်ခုချင်းစစ်ပါ။ နှစ်ခုလုံး `200 OK` ရမယ်။ ဝင်ကြည့်ထားတဲ့ request ကို လိုက်ရှာပါ။

```sh
docker logs --tail 5 web-a
docker stop web-a
docker ps
docker ps -a
```

Browser နှစ်ခုလုံးကို refresh လုပ်ပါ။ `18081` က connection မရတော့ဘဲ `18082` က ဆက်အလုပ်လုပ်မယ်။ `docker ps -a` မှာ `web-a` ကို `Exited` အဖြစ် တွေ့ရမယ်။ ပြန်ဖွင့်ပြီး နှစ်ခုလုံး ဘယ် image က လာလဲ စစ်ပါ။

```sh
docker start web-a
docker inspect --format '{{.Name}} {{.Image}} {{.State.Status}}' web-a web-b
```

## ပြဿနာရှာနည်း

- `address already in use` ဆိုရင် host port ကို အခြား process က ယူထားနိုင်တယ်။ `docker ps -a` နဲ့ စစ်ပါ။ မတက်လိုက်တဲ့ ကိုယ့် Lab container က `Created` အဖြစ် ကျန်ရင် အဲဒီတစ်ခုကိုသာ ဖယ်ပြီး host port အလွတ်နဲ့ ပြန်ဆောက်ပါ။
- `name is already in use` ဆိုရင် ရပ်ထားတဲ့ container ပါ နာမည်ယူထားနိုင်တယ်။ `run` က အသစ်ဆောက်တယ်။ `start` က ရှိပြီးသားကို ပြန်ဖွင့်တယ်။

## လေ့ကျင့်ခန်း

`web-c` ကို `18083` ကနေ ကြည့်ချင်တယ်။ Image ထပ်ဆောက်ဖို့ လိုသလား။ Container သုံးခုလုံး port 80 နဲ့ ဘာကြောင့် မတိုက်တာလဲ။

<details><summary>အဖြေကြည့်ရန်</summary>

```sh
docker run -d --name web-c -p 127.0.0.1:18083:80 nginx:alpine
docker port web-c
docker stop web-c
docker rm web-c
```

ဒီ bridge network မှာ container တစ်ခုစီရဲ့ network namespace သီးခြားဖြစ်လို့ port 80 ကို ကိုယ်စီ သုံးနိုင်တယ်။ Host ဘက်မှာ IP တူ၊ protocol တူရင် သီးခြား port လိုတယ်။ Process လည်း သီးခြားဖြစ်လို့ တစ်ခုရပ်တာနဲ့ ကျန်နှစ်ခု မရပ်ပါဘူး။

</details>

`web-a` နဲ့ `web-b` ကို Phase 03 မှာ ဆက်သုံးမယ်။

## ဆက်ဖတ်ရန်

[Docker architecture](https://docs.docker.com/get-started/docker-overview/) · [Port publishing](https://docs.docker.com/engine/network/port-publishing/)

---

[သင်ခန်းစာအားလုံး](../README.md) · [Phase 02](../02-installation/README.md) →

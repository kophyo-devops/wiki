[← Phase 03](../03-containers/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 05](../05-storage/README.md) →

# Phase 04 · Docker Networking

Service name နဲ့ ချိတ်ပြီး DNS၊ TCP နဲ့ HTTP အမှားတွေ ခွဲနိုင်မယ်။

## Reverse proxy ထဲက localhost က ဘယ်စက်လဲ

Host ပေါ်မှာ NGINX က `127.0.0.1:3000` ကို ခေါ်ခဲ့ဖူးမယ်။ Proxy ကို container ထဲရွှေ့လိုက်ရင် အဲဒီလိပ်စာက proxy ကိုယ်တိုင်ကို ပြန်ညွှန်းတော့တယ်။ သီးခြား app ဆီပို့ဖို့ user-defined bridge တစ်ခုတည်းမှာ ထားပြီး service name နဲ့ ခေါ်ကြည့်မယ်။

```mermaid
flowchart LR
    H["Host · 18084"] --> W["site · 80"]
    subgraph N["dlearn-net"]
      C["client"] -->|"site:80"| W
      C -->|"localhost"| C
    end
```

## Lab · တစ်ဖက်ချင်းခွဲပြီး စစ်မယ်

```bash
docker network create dlearn-net
docker run -d --name site --network dlearn-net -p 127.0.0.1:18084:80 nginx:alpine
docker run -d --name client --network dlearn-net busybox:1.37 sleep 3600
docker network inspect dlearn-net --format '{{json .Containers}}' | jq
curl -I http://127.0.0.1:18084
docker exec client nslookup site
docker exec client wget -S -O /dev/null http://site:80/
```

`nslookup` ရဲ့ address က network inspect ထဲက `site` IP နဲ့ တူရမယ်။ `wget` မှာ HTTP 200 ရရမယ်။ Client က host port 18084 ကို ဖြတ်စရာမလိုဘူး။ `sleep 3600` တစ်နာရီပြည့်ရင် client ရပ်မယ်။ `docker start client` နဲ့ ပြန်ဖွင့်နိုင်တယ်။

### အမှား သုံးမျိုး ခွဲကြည့်ပါ

တစ်ကြောင်းချင်း run ပါ။ ပထမသုံးခုက fail ဖြစ်ဖို့ ရည်ရွယ်ထားပါတယ်။

```bash
docker exec client wget -T 3 -O - http://127.0.0.1:80/
docker exec client wget -T 3 -O - http://site:18084/
docker exec client wget -T 3 -O - http://absent.invalid/
docker exec client wget -S -O - http://site/missing
```

| အခြေအနေ | သိရတာ | ဆက်စစ်ရမယ့်နေရာ |
| --- | --- | --- |
| localhost မှာ refused | Client ထဲမှာ web server မရှိ | Destination host |
| site:18084 မှာ refused | နာမည်မှန်ပေမယ့် site ထဲမှာ အဲဒီ port မဖွင့်ထား | App listen port |
| bad address | IP မရသေး | Typo၊ network membership၊ DNS |
| HTTP 404 | DNS နဲ့ TCP ကျော်ပြီး HTTP server က ပြန်ဖြေနိုင်ပြီ | URI၊ file နဲ့ route |

Timeout တစ်ခုတည်းနဲ့ firewall ပိတ်ထားတယ်လို့ ကောက်ချက်မချပါနဲ့။ Route၊ packet filter၊ app response ကြာချိန်ကို ခွဲစစ်ပါ။

## လေ့ကျင့်ခန်း

Host browser က site ကို ဆက်ကြည့်နိုင်ပေမယ့် client က မကြည့်နိုင်အောင် စမ်းပါ။ Site ဘက် မပြောင်းဘဲ client ဘက်ကပဲ လုပ်ပါ။

<details><summary>အဖြေကြည့်ရန်</summary>

```bash
docker network disconnect dlearn-net client
curl -I http://127.0.0.1:18084
docker exec client wget -T 3 -O - http://site/
docker network connect dlearn-net client
docker exec client wget -S -O /dev/null http://site/
```

Host port က `site` ဆီ publish ထားတာမို့ client ကို network မှ ဖြုတ်တာနဲ့ Host access မပျက်ဘူး။ ပြန်ချိတ်တဲ့အခါ IP ပြောင်းနိုင်လို့ IP ကို config မှာ ပုံသေမရေးပါနဲ့။

</details>

## Lab ရှင်းရန်

```bash
docker stop client site
docker rm client site
docker network rm dlearn-net
```

## ဆက်ဖတ်ရန်

[Bridge networks](https://docs.docker.com/engine/network/drivers/bridge/) · [Compose networking](https://docs.docker.com/compose/how-tos/networking/)

---

[← Phase 03](../03-containers/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 05](../05-storage/README.md) →

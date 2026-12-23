[← Phase 13](../13-recovery/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 15](../15-production/README.md) →

# Phase 14 · High Availability & Scaling

Replica တိုးပြီး process နဲ့ host ပျက်တဲ့အခြေအနေ နှစ်မျိုး စမ်းနိုင်မယ်။

## API သုံးခု run ထားပြီး VM ပျက်သွားရင်

VM တစ်လုံးပေါ်က API သုံးခုက process တစ်ခု ပျက်သွားချိန်မှာ အသုံးဝင်တယ်။ အဲဒီ VM ပျက်သွားရင် သုံးခုလုံး ပျောက်နိုင်တယ်။ ပထမ Lab မှာ process ကို စမ်းမယ်။ ဒုတိယ Lab မှာ VM အဆင့်ကို စမ်းမယ်။

## Lab A · Single host မှာ scale လုပ်မယ်

```bash
cd "$LEARN/project"
docker compose up -d --scale api=3 --wait --wait-timeout 120
docker compose ps api
sleep 6
for i in {1..24}; do
  curl -fsS http://127.0.0.1:18080/api/tickets | jq -r .instance
done | sort | uniq -c
```

API က host port ပုံသေ မချိတ်ထားဘူး။ `container_name` လည်း ပုံသေမထားဘူး။ Replica တစ်ခုစီက port 3000 သုံးနိုင်တယ်။ [NGINX config](../project/web/nginx.conf) မှာ runtime DNS resolution နဲ့ cache သက်တမ်း ၅ စက္ကန့် သတ်မှတ်ထားတယ်။ Request တိုင်း အရေအတွက် တိတိကျကျ ညီဖို့ မလိုပါဘူး။ Instance တစ်ခုတည်းပဲ တွေ့ရင် DNS အဖြေနဲ့ replica count ကို အရင်ကြည့်ပါ။

```bash
docker compose exec -T api node -e "require('node:dns').resolve4('api',console.log)"
ONE=$(docker compose ps -q api | sed -n '1p')
test -n "$ONE" && docker stop "$ONE"
docker compose ps -a api
for i in {1..12}; do
  curl -sS --max-time 8 -o /dev/null -w '%{http_code}\n' http://127.0.0.1:18080/api/tickets
  sleep 1
done
docker compose up -d --scale api=3 --wait
docker compose up -d --scale api=1 --wait
```

ရွေးထားတဲ့ container ရပ်ပြီး DNS cache ထဲ IP အဟောင်း ခဏကျန်နိုင်လို့ 502 ရနိုင်တယ်။ Standalone Compose က manually stopped replica အတွက် replacement အသစ်ကို အမြဲလိုက်ဆောက်ပေးမယ့် scheduler မဟုတ်ဘူး။ API pool တစ်ခု max 5 ထားလို့ replica 3 ခုအတွက် connection 15 ခုအထိ လိုနိုင်တယ်။ Rolling update အချိန် ထပ်တိုးလာနိုင်တာပါ တွက်ပါ။

## Lab B · VM သုံးလုံးမှာ Swarm လေ့ကျင့်မယ်

သီးသန့် Lab VM သုံးလုံး၊ မတူတဲ့ hostname၊ အချင်းချင်းရောက်နိုင်တဲ့ fixed private IP သုံးပါ။ ဥပမာ `sw1`၊ `sw2`၊ `sw3` ပါ။ ရှိပြီးသား production cluster မသုံးပါနဲ့။ VM တစ်လုံးစီမှာ `docker info --format '{{.Swarm.LocalNodeState}}'` က `inactive` ဖြစ်မှ စပါ။

| Port | ခွင့်ပြုမယ့်နေရာ |
| --- | --- |
| TCP 2377 | Cluster nodes မှ managers ဆီ |
| TCP/UDP 7946 | Nodes အချင်းချင်း |
| UDP 4789 | Trusted overlay peers အချင်းချင်းသာ |
| TCP 18094 | Lab HTTP client သာ၊ Swarm ingress က node တိုင်းမှာ publish လုပ်နိုင်တယ် |

```mermaid
flowchart TD
    C["Lab client"] --> L["Ingress routing mesh"]
    L --> S1["sw1 · manager"]
    L --> S2["sw2 · manager"]
    L --> S3["sw3 · manager"]
    S1 --- S2
    S2 --- S3
    S3 --- S1
```

**sw1** ပေါ်မှာ `ip -br addr` နဲ့ စစ်ပြီး VM ရဲ့ private IP အမှန်ကို ထည့်ပါ။

```bash
read -r -p 'sw1 private IP > ' SW1
docker swarm init --advertise-addr "$SW1"
docker swarm join-token manager
```

ထွက်လာတဲ့ `docker swarm join ...` command ကို `sw2` နဲ့ `sw3` ရဲ့ private terminal မှာ တစ်ကြိမ်စီ run ပါ။ Interface များရင် `--advertise-addr` မှာ သက်ဆိုင်ရာ VM ရဲ့ private IP သတ်မှတ်ပါ။ Join token ကို Git၊ chat နဲ့ log ထဲ မထည့်ပါနဲ့။ ဒီသုံးလုံးစလုံး manager အဖြစ် သုံးတာက Lab အတွက်ပါ။

**sw1** ကနေ ပြန်စစ်ပါ။

```bash
docker node ls
docker service create --name dlearn-ha --replicas 3 \
  --publish published=18094,target=80 --replicas-max-per-node 2 nginx:alpine
docker service ps dlearn-ha
curl -I "http://$SW1:18094/"
```

`docker node ls` မှာ Leader တစ်လုံးနဲ့ Reachable နှစ်လုံး၊ `docker service ls` မှာ 3/3 ရမှ ဆက်ပါ။ Manager ၃ လုံးမှာ quorum ၂ လုံးလိုတယ်။ Manager တစ်လုံးပျက်နိုင်တယ်။ နှစ်လုံးတစ်ပြိုင်နက် ပျက်ရင် control plane က ဆုံးဖြတ်ချက် အသစ်မချနိုင်တော့ဘူး။

### Planned maintenance နဲ့ node failure ကွာခြားချက်

```bash
docker node update --availability drain sw3
docker service ps dlearn-ha
docker node ls
curl -I "http://$SW1:18094/"
docker node update --availability active sw3
```

`drain` က task တွေကို ရွှေ့ပေးပြီး manager မဲပေးခွင့်ကို ဆက်ထားတယ်။ `active` ပြန်လုပ်တာနဲ့ task ပြန်မျှသွားဖို့ မသေချာဘူး။ တကယ့် node failure စမ်းချင်ရင် test service သာရှိတဲ့ isolated VM တွေမှာ quorum သုံးလုံးစလုံး ကောင်းကြောင်း အရင်စစ်ပါ။ Task ရှိတဲ့ follower တစ်လုံးတည်းကို hypervisor ကနေ shutdown လုပ်ပြီး ကျန် manager မှာ `docker node ls`၊ `docker service ps dlearn-ha` နဲ့ HTTP status ကို အချိန်မှတ်ကြည့်ပါ။ ပြီးတာနဲ့ VM ပြန်ဖွင့်ပြီး Ready နဲ့ Reachable ပြန်ရမှ နောက်စမ်းသပ်ချက်လုပ်ပါ။

## လေ့ကျင့်ခန်း

PostgreSQL container ကို replica သုံးခုတိုးလိုက်ရုံနဲ့ HA ဖြစ်သလား။

<details><summary>အဖြေကြည့်ရန်</summary>

မဖြစ်ပါဘူး။ Node-local volume တစ်ခုချင်းမှာ မတူတဲ့ data ဖြစ်နိုင်တယ်။ Database replication၊ primary ရွေးချယ်မှု၊ fencing၊ client failover နဲ့ backup တွေ သီးခြားလိုတယ်။ Swarm Lab က stateless NGINX အတွက်ပဲ ဖြစ်တယ်။ Helpdesk မှာ web၊ DB၊ cache နဲ့ host တို့က failure point တွေ ဖြစ်နေသေးတယ်။

</details>

## ရှင်းလင်းခြင်း

Test service ကို `docker service rm dlearn-ha` နဲ့ ဖယ်ပါ။ Swarm ကို ဆက်ထားလို့ရတယ်။ ဒီ Lab အတွက် အသစ်ဆောက်ထားတဲ့ VM တွေကိုပဲ ဖျက်သိမ်းမယ်ဆိုရင် `sw1` ကနေ အခြား manager တစ်လုံးစီကို `docker node demote sw3`၊ `docker node demote sw2` လုပ်ပြီး သက်ဆိုင်ရာ node မှာ `docker swarm leave` သုံးပါ။ နောက်ဆုံး sw1 မှာ အခြား service မရှိကြောင်း စစ်ပြီး Lab cluster ကို တကယ်ဖျက်မယ့်အခါမှသာ `docker swarm leave --force` လုပ်ပါ။

## ဆက်ဖတ်ရန်

[Swarm lab](https://docs.docker.com/engine/swarm/swarm-tutorial/) · [Quorum](https://docs.docker.com/engine/swarm/admin_guide/)

---

[← Phase 13](../13-recovery/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 15](../15-production/README.md) →

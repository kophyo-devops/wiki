[← Phase 07](../07-compose/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 09](../09-registry/README.md) →

# Phase 08 · Multi-Container Application

Next.js၊ NGINX၊ Node.js၊ PostgreSQL နဲ့ Redis ပါတဲ့ Helpdesk ကို run နိုင်မယ်။

## Ticket ခလုတ်နှိပ်လိုက်ရင် ဘာဖြစ်လဲ

[Helpdesk Lab](../project/README.md) မှာ Next.js ကို build အဆင့်မှာ HTML/JS ထုတ်တယ်။ NGINX က အဲဒီဖိုင်တွေကို ပေးပြီး API request ကို Node.js ဆီ ပို့တယ်။ ထို့ကြောင့် runtime မှာ frontend အတွက် Node process ထပ်မလိုဘူး။

```mermaid
flowchart TD
    B["Browser · 127.0.0.1:18080"] --> W
    subgraph F["front"]
       W["web · NGINX 8080"] -->|"GET /"| H["Next.js static files"]
       W -->|"POST /api/tickets"| A["api · Node.js 3000"]
       W -->|"GET /api/tickets"| A
    end
    subgraph D["data · internal"]
       P[("PostgreSQL 5432")]
       R[("Redis 6379")]
    end
    A -->|"INSERT / SELECT"| P
    A -->|"INCR page-views"| R
```

API က network နှစ်ခုလုံးမှာ ပါတယ်။ `web` ကို `data` network ထဲ မထည့်ထားဘူး။ `db` နဲ့ `cache` မှာ host port မဖွင့်ထားဘူး။

## Lab A · အစကနေ တင်မယ်

```bash
cd "$LEARN/project"
bash prepare.sh
docker compose config --services
docker compose build --pull
docker compose up -d --no-build --wait --wait-timeout 150
docker compose ps
bash smoke.sh
```

[Compose](../project/compose.yaml) ထဲက health check အစဉ်က `db` နဲ့ `cache` အသင့်ဖြစ်မှ `api` စမယ်။ API က table ဖတ်ပြီး Redis PING ခေါ်နိုင်မှ `web` စမယ်။ Database စတင်ချိန်မှာ [init script](../project/db/01-init.sh) က empty volume ဖြစ်မှ table နဲ့ app user ကို ဆောက်တယ်။

## Lab B · Browser၊ API နဲ့ database မှာ တူမတူ စစ်မယ်

```bash
BASE=http://127.0.0.1:18080
curl -fsS "$BASE/api/tickets" | jq
curl -fsS -X POST "$BASE/api/tickets" | jq
curl -fsS "$BASE/api/tickets" | jq
docker compose exec -T db psql -U postgres -d helpdesk -c 'SELECT count(*) FROM public.tickets;'
docker compose exec -T cache redis-cli GET page-views
```

POST တစ်ကြိမ်မှာ `id` အသစ်တစ်ခု ပြန်ရမယ်။ GET က `tickets` နဲ့ SQL count တူရမယ်။ `views` က GET ခေါ်တိုင်း တိုးတယ်။ Browser refresh လုပ်ရင်လည်း တိုးနိုင်တယ်။ App မှာ idempotency key မပါလို့ POST timeout ဖြစ်ရင် စာရင်းအရင်စစ်ပြီးမှ ထပ်ပို့ပါ။

## Lab C · ဒေတာနှစ်မျိုးကို နှိုင်းမယ်

```bash
docker compose restart cache
docker compose up -d --wait --wait-timeout 90
curl -fsS "$BASE/api/tickets" | jq
docker compose up -d --force-recreate --no-deps --wait api
curl --retry 3 --retry-delay 2 -fsS "$BASE/api/tickets" | jq
```

Redis persistence ပိတ်ထားလို့ `views` ပြန်စမယ်။ `tickets` က PostgreSQL volume ထဲမှာရှိလို့ ဆက်ရှိမယ်။ API ပြန်ဆောက်လို့ `instance` ပြောင်းသွားနိုင်တယ်။

## ပြဿနာရှာနည်း

| လက္ခဏာ | စစ်ရန် |
| --- | --- |
| Build မှာ package-lock မတွေ့ | `bash prepare.sh` အောင်မအောင်၊ Docker Hub နဲ့ npm access စစ်ပါ |
| DB healthy ဖြစ်ပေမယ့် API မတက် | `docker compose logs --tail 60 api db` နဲ့ role၊ init၊ secret file permission စစ်ပါ |
| Page ပေါ်ပြီး counter မရ | `curl -i "$BASE/ready"` နဲ့ `docker compose logs --tail 30 web api` ကို ကြည့်ပါ |
| 18080 ယူထားပြီးသား | `export LAB_PORT=18088` သတ်မှတ်ပြီး `up` ပြန်လုပ်ပါ။ နောက် Lab URL နဲ့ command တွေကိုပါ ကိုက်အောင်ပြောင်းပါ |

## လေ့ကျင့်ခန်း

API ပိတ်ထားရင် home page အလုပ်လုပ်နေသေးလား။ Load balancer က ဘယ် path ကို စစ်သင့်လဲ။

<details><summary>ကိုယ်တိုင်စမ်းပြီး အဖြေကြည့်ရန်</summary>

```bash
docker compose stop api
curl -s -o /dev/null -w '%{http_code}\n' "$BASE/"
curl -i "$BASE/ready"
docker compose up -d --wait --wait-timeout 90
bash smoke.sh
```

`/` က static HTML ဖြစ်လို့ 200 ရနိုင်တယ်။ `/ready` မှာ API မရောက်ရင် 502၊ API ရောက်ပြီး DB သို့မဟုတ် Redis ချိတ်မရရင် 503 ဖြစ်နိုင်တယ်။ Traffic လွှဲဖို့ readiness ကို စစ်ပါ။ API ရဲ့ `/live` က process စစ်ဖို့သာ ဖြစ်တယ်။

</details>

## ဆက်ဖတ်ရန်

[Static export](https://nextjs.org/docs/app/guides/static-exports) · [PostgreSQL image](https://hub.docker.com/_/postgres) · [Redis client](https://redis.io/docs/latest/develop/clients/nodejs/)

---

[← Phase 07](../07-compose/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 09](../09-registry/README.md) →

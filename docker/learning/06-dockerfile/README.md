[← Phase 05](../05-storage/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 07](../07-compose/README.md) →

# Phase 06 · Dockerfile & Image Building

Node.js app ကို non-root image အဖြစ် build ပြီး health စစ်နိုင်မယ်။

## Source code ကနေ Image ထိ

[server.mjs](app/server.mjs) က `/` နဲ့ `/health` မှာ 200၊ တခြား path မှာ 404 ပြန်တယ်။ [Dockerfile](app/Dockerfile) နဲ့ [.dockerignore](app/.dockerignore) ကို ဘေးချင်းယှဉ်ဖတ်ပါ။

```mermaid
flowchart TD
    S["Build context"] --> I[".dockerignore"]
    I --> C["check stage · node --check"]
    C -->|"COPY --from=check"| R["runtime · USER node"]
    R --> T["dlearn-node:v1"]
    T --> P["Host 18086 → app 3000"]
```

| Instruction | ဒီ project မှာ သုံးတဲ့အကြောင်း |
| --- | --- |
| `FROM ... AS check` | Syntax မှားရင် build အဆင့်မှာပဲ သိချင်တယ် |
| `WORKDIR` / `COPY` | Host က file ကို image ထဲက သိထားတဲ့ path မှာ ထားတယ် |
| `RUN` | Image ဆောက်ချိန်မှာ အလုပ်လုပ်တယ် |
| `USER node` | App process အတွက် root မလိုဘူး |
| `EXPOSE 3000` | App သုံးမယ့် port ကို ဖော်ပြတယ်။ Host မှာ ဖွင့်ဖို့ `-p` လိုတယ် |
| `HEALTHCHECK` | Container အတွင်းကနေ HTTP response စစ်တယ် |
| `CMD` | Container စချိန်မှာ run တဲ့ default command ပါ |

## Lab · Build လုပ်ပြီး စစ်မယ်

```bash
cd "$LEARN/06-dockerfile/app"
docker build --pull -t dlearn-node:v1 .
docker image history dlearn-node:v1
docker run -d --name node06 -p 127.0.0.1:18086:3000 dlearn-node:v1
docker exec node06 id
curl -i http://127.0.0.1:18086/health
curl -i http://127.0.0.1:18086/missing
docker inspect --format '{{json .State.Health}}' node06 | jq
```

နောက်ဆုံးက `.` ဟာ build context ပါ။ Repo တစ်ခုလုံး ပို့စရာမလိုဘူး။ `id` မှာ uid 0 မဖြစ်ရဘူး။ ၅ စက္ကန့်အကြာ `starting` ကနေ `healthy` ဖြစ်လာမယ်။ 404 ကိုယ်တိုင်စမ်းတာနဲ့ health check fail မဖြစ်ဘူး။ သူစစ်နေတာ `/health` ပါ။

## Build cache ကို မြင်အောင် စမ်းပါ

```bash
docker build --progress=plain -t dlearn-node:v1 .
DEMO=$(mktemp -d)
cp Dockerfile .dockerignore server.mjs "$DEMO/"
sed -i 's/Docker lab v1/Docker lab v2/' "$DEMO/server.mjs"
docker build --progress=plain -t dlearn-node:v2 "$DEMO"
docker run -d --name node06b -p 127.0.0.1:18096:3000 dlearn-node:v2
curl -fsS http://127.0.0.1:18086
curl -fsS http://127.0.0.1:18096
```

ထပ် build တဲ့အခါ မပြောင်းတဲ့ step တွေမှာ `CACHED` မြင်နိုင်မယ်။ Source ပြောင်းသွားရင် သက်ဆိုင်ရာ `COPY` နဲ့ နောက်ဆက်တွဲ step တွေ ပြန်လုပ်ရတယ်။ Dependency ပါတဲ့ [API Dockerfile](../project/api/Dockerfile) မှာ package နဲ့ lockfile ကို source မတိုင်ခင် ကူးထားရတဲ့အကြောင်းက အဲဒါပါ။

## လေ့ကျင့်ခန်း

Build မအောင်တဲ့ v3 ကြောင့် v1 ပျက်မလား။ အခုနက ယာယီ folder ထဲမှာပဲ စမ်းပါ။

<details><summary>အဖြေကြည့်ရန်</summary>

```bash
printf '\nconst broken = ;\n' >> "$DEMO/server.mjs"
docker build -t dlearn-node:v3 "$DEMO"
curl -fsS http://127.0.0.1:18086
```

`node --check` မှာ fail ဖြစ်မယ်။ အရင်က run ထားတဲ့ v1 မှာ `Docker lab v1` ဆက်ရမယ်။ Build နဲ့ deploy ကို ခွဲထားတဲ့ အကျိုးတစ်ခုပါ။

</details>

```bash
docker stop node06 node06b
docker rm node06 node06b
```

`dlearn-node:v1` ကို Phase 09 registry lab မှာ ဆက်သုံးမယ်။

## ဆက်ဖတ်ရန်

[Multi-stage builds](https://docs.docker.com/build/building/multi-stage/) · [Dockerfile](https://docs.docker.com/reference/dockerfile/)

---

[← Phase 05](../05-storage/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 07](../07-compose/README.md) →

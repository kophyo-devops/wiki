[← Phase 06](../06-dockerfile/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 08](../08-multi-container/README.md) →

# Phase 07 · Docker Compose

NGINX နဲ့ app ကို Compose နဲ့တင်ပြီး 502 ကို ရှာတတ်မယ်။

## Command တစ်ကြောင်းစီကနေ compose.yaml ဆီ

[compose.yaml](compose.yaml) ထဲက `app` က Phase 06 ရဲ့ source ကို build တယ်။ `proxy` က [default.conf](default.conf) ကို read-only mount လုပ်ပြီး app ရဲ့ health check အောင်မှ စတယ်။

| docker run မှာ | Compose မှာ |
| --- | --- |
| `-p` | `ports` |
| `--mount` | `volumes` |
| `--network` | `networks` |
| image အမည် | `image` |
| `docker build` ရဲ့ context | `build` |

## Lab · မတင်ခင် render လုပ်ထားတဲ့ config ကိုကြည့်ပါ

```bash
cd "$LEARN/07-compose"
docker compose config --quiet
docker compose config --services
docker compose config
docker compose up -d --build --wait --wait-timeout 120
docker compose ps
curl -i http://127.0.0.1:18087/
docker compose exec proxy nginx -t
```

`Docker lab v1` ပြန်ရမယ်။ `proxy` တစ်ခုပဲ host port ဖွင့်ထားတယ်။ Config ထဲက `app:3000` က Docker DNS ကို သုံးတယ်။ `depends_on` ရဲ့ `service_healthy` က စတင်ချိန်ကို ထိန်းတယ်။ နောက်မှ dependency ပျက်ရင် သီးခြားကိုင်တွယ်ရမယ်။

## Lab · 502 ကို ကိုယ်တိုင်ရှာမယ်

```bash
docker compose stop app
curl -i http://127.0.0.1:18087/
docker compose ps -a
docker compose logs --tail 20 proxy app
docker compose start app
docker compose up -d --wait --wait-timeout 60
curl -i http://127.0.0.1:18087/
```

App ရပ်ချိန်မှာ proxy ဆီ request ရောက်သေးလို့ 502 မြင်ရနိုင်တယ်။ `connect() failed` သို့မဟုတ် `could not be resolved` ဆိုတာ upstream ကို ပြန်စစ်ဖို့ သဲလွန်စပါ။ App ပြန်တက်စ DNS cache သက်တမ်း ၅ စက္ကန့်အတွင်း ခဏစောင့်ပြီး ထပ်စမ်းပါ။

## လေ့ကျင့်ခန်း

YAML မပြင်ဘဲ host port ကို 18097 ပြောင်းပါ။ `restart` လုပ်ရုံနဲ့ ရမလား။

<details><summary>အဖြေကြည့်ရန်</summary>

```bash
LAB_PORT=18097 docker compose config | grep published
LAB_PORT=18097 docker compose up -d --wait
curl -fsS http://127.0.0.1:18097/
docker compose port proxy 80
docker compose up -d --wait
```

Shell variable က command တစ်ကြောင်းစာပဲ ဖြစ်တယ်။ `${LAB_PORT:-18087}` ကို Compose က container မဆောက်ခင် အစားထိုးတယ်။ `restart` က မူရင်း container ကိုပဲ ပြန်ဖွင့်တယ်။ `up` က config ပြောင်းသွားတာကို တွေ့ရင် ပြန်ဆောက်ပေးတယ်။ နောက်ဆုံး `up` က default port ဆီ ပြန်သွားမယ်။

</details>

## Lab ရှင်းရန်

```bash
docker compose down
```

`stop` က container ကိုထားပြီး ရပ်တယ်။ `down` က project ရဲ့ container နဲ့ ပုံမှန် network တွေ ဖယ်တယ်။ `down -v` က project ပိုင် volume တွေပါ ဖျက်နိုင်လို့ database ပါတဲ့ project မှာ သတိထားပါ။

## ဆက်ဖတ်ရန်

[Startup order](https://docs.docker.com/compose/how-tos/startup-order/) · [Compose up](https://docs.docker.com/reference/cli/docker/compose/up/)

---

[← Phase 06](../06-dockerfile/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 08](../08-multi-container/README.md) →

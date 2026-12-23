[သင်ခန်းစာအားလုံး](../README.md) · [Phase 08](../08-multi-container/README.md) · [Phase 15](../15-production/README.md)

# Helpdesk Lab

စာမျက်နှာပေါ်က ခလုတ်ကို နှိပ်တိုင်း နမူနာ ticket တစ်ခု ထည့်မယ်။ ဝန်ထမ်းအမည်၊ စက်အချက်အလက်နဲ့ တကယ့် ticket စာသားတွေ ထည့်စရာမလိုပါဘူး။

## အမြန်စမ်းရန်

[Phase 02](../02-installation/README.md) အတိုင်း Ubuntu သို့မဟုတ် WSL မှာ Bash၊ curl၊ jq၊ OpenSSL နဲ့ Docker Compose ပြင်ထားပါ။ Repo root ကနေ အောက်ပါအတိုင်း စပါ။

```bash
cd docker/learning/project
docker context show
bash prepare.sh
docker compose build --pull
docker compose up -d --no-build --wait --wait-timeout 150
docker compose ps
bash smoke.sh
```

`http://127.0.0.1:18080` ဖွင့်ပါ။ `db`၊ `cache`၊ `api` နဲ့ `web` လေးခု healthy ဖြစ်ပြီး `smoke.sh` က OK ထွက်ရမယ်။ Smoke test တစ်ခါ run တိုင်း Redis ရဲ့ views ကို တစ်ကြိမ်တိုးတယ်။ Ticket အသစ် မထည့်ပါဘူး။

[prepare.sh](prepare.sh) က ပထမအကြိမ်မှာ password သုံးခုကို `.local` အောက်မှာ သီးသန့်ထုတ်ပြီး `api` နဲ့ `web` အတွက် lockfile နှစ်ခု ဖန်တီးမယ်။ Docker Hub နဲ့ npm registry သုံးခွင့် လိုတယ်။ ထပ် run ရင် ရှိပြီးသား password နဲ့ lockfile ကို ပြန်သုံးတယ်။ Version အသစ်တွေကို အတည်ပြုမထားသေးတဲ့ ပထမဆုံး build ဟာ lab အတွက်ပဲ ဖြစ်တယ်။ CI အတွက် lockfile နှစ်ခုကို review လုပ်ပြီး မိမိထိန်းချုပ်တဲ့ training repo မှာ သိမ်းပါ။

## Ticket တစ်ခုထည့်ပြီး အစအဆုံး စစ်မယ်

စာမျက်နှာပေါ်က ခလုတ်အစား terminal ကနေ လုပ်ချင်ရင် အောက်ပါအတိုင်း စမ်းနိုင်ပါတယ်။ Lab မှာ တခြားသူ ထပ်မရေးနေချိန် လုပ်ပါ။

```bash
URL=http://127.0.0.1:18080/api/tickets
FIRST=$(curl -fsS "$URL" | jq -er '.tickets | tonumber')
curl -fsS -X POST "$URL" | jq -e '.id'
curl -fsS "$URL" | jq -e --argjson first "$FIRST" '(.tickets | tonumber) == ($first + 1)'
DEST=$(bash backup.sh) && bash restore-check.sh "$DEST"
```

နောက်ဆုံးမှာ `true` နဲ့ `Restore OK` ရရမယ်။ ပြန်တင်တဲ့နေရာက သီးခြား container ဖြစ်တယ်။ မူရင်း Lab DB မှာ စမ်းထည့်ထားတဲ့ ticket တစ်ခု ဆက်ရှိမယ်။

## လိုက်ဖတ်ရမယ့် ဖိုင်များ

| ဘာလုပ်ချင်လဲ | ဖိုင် | စစ်ရမယ့်အချက် |
| --- | --- | --- |
| Service တွေ ချိတ်မယ် | [Compose](compose.yaml) | `front`၊ `data`၊ health check နဲ့ volume |
| ပထမဆုံး DB ပြင်မယ် | [init](db/01-init.sh) | `desk_app` အတွက် SELECT နဲ့ INSERT |
| Request တစ်ခုကို လိုက်ဖတ်မယ် | [Page](web/pages/index.jsx) → [NGINX](web/nginx.conf) → [HTTP handler](api/handler.mjs) → [DB/Redis](api/server.mjs) | `/api/tickets` |
| Image ဆောက်မယ် | [API](api/Dockerfile) · [Web](web/Dockerfile) | Node dependency နဲ့ static export |
| Test လုပ်မယ် | [Unit test](api/handler.test.mjs) · [Smoke test](smoke.sh) | Fake store ဖြင့် process အတွင်းစစ်တာနဲ့ တကယ့် HTTP response စစ်တာ |
| Monitor ထည့်မယ် | [Overlay](monitoring.yaml) · [Prometheus](monitor/prometheus.yml) · [Alerts](monitor/rules.yml) · [Grafana](monitor/datasource.yaml) | [Phase 11](../11-monitoring/README.md) |
| CI/CD | [Jenkinsfile](Jenkinsfile) · [CI](ci.sh) · [Publish](publish.sh) · [Deploy](deploy.sh) | [Phase 12](../12-cicd/README.md) နဲ့ [15](../15-production/README.md) |
| Data ပြန်စစ်မယ် | [Backup](backup.sh) · [Restore check](restore-check.sh) | [Phase 13](../13-recovery/README.md) |

## ခဏရပ်မယ်၊ ပြန်တင်မယ်

```bash
docker compose stop
docker compose start
docker compose ps
```

App container တွေပဲ ရှင်းချင်ရင် `docker compose down` သုံးပါ။ Monitoring ပါတင်ထားရင် `docker compose -f compose.yaml -f monitoring.yaml down` သုံးပါ။ Database volume နဲ့ `.local` ကို တွဲထိန်းထားပါ။ Password file ပျောက်ရင် အသစ်ထုတ်ရုံနဲ့ ရှိပြီးသား DB role ရဲ့ password မပြောင်းပါဘူး။

## အသုံးပြုနိုင်တဲ့ အတိုင်းအတာ

ဒီ lab မှာ Next.js ကို static export လုပ်ပြီး NGINX က serve တယ်။ SSR၊ အသုံးပြုသူ login၊ audit trail၊ rate limit နဲ့ redundant DB မပါပါဘူး။ Redis ကို private data network ထဲက disposable counter အဖြစ်သာ သုံးထားတယ်။ External access မဖွင့်မီ authentication၊ TLS၊ Redis ACL၊ DR၊ capacity နဲ့ change review ကို [Phase 15](../15-production/README.md) အတိုင်း သီးခြားပြင်ရမယ်။

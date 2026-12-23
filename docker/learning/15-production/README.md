[← Phase 14](../14-ha/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Helpdesk Lab](../project/README.md)

# Phase 15 · Production Deployment & Troubleshooting

Release စစ်ဆေးတာ၊ ပြဿနာရှာတာနဲ့ rollback ကို အစအဆုံး လေ့ကျင့်နိုင်မယ်။

## နောက်ဆုံး Lab · Ticket မပျောက်ဘဲ version ပြောင်းမယ်

Release တစ်ခုအတွက် အောင်မြင်မှုကို deploy command အဆုံးထိ ပြီးတာနဲ့ မဆုံးဖြတ်ပါနဲ့။ Ticket အဟောင်း ဖတ်လို့ရရမယ်။ Version မှန်ရမယ်။ Error တက်လာရင် ဘယ်သူက ဘယ် version ဆီ ပြန်သွားမလဲ အရင်သတ်မှတ်ထားရမယ်။

```mermaid
flowchart TD
    B["Backup + restore evidence"] --> U["UAT · same image digests"]
    U --> Q{"Change approved?"}
    Q -->|No| H["Hold release"]
    Q -->|Yes| P["Update API and web"]
    P --> S{"Ready + smoke + data OK?"}
    S -->|Yes| M["Observe and record"]
    S -->|No| R["Restore previous images"]
    R --> V{"Old service healthy?"}
    V -->|Yes| H
    V -->|No| I["Escalate incident"]
```

## ၁။ တင်မယ့်အချိန် မတိုင်ခင်

| စစ်ရမယ့်အရာ | ဖြတ်ရမယ့် စစ်ဆေးချက် |
| --- | --- |
| Environment | Host၊ Docker context၊ Compose project၊ DNS၊ TLS နဲ့ traffic owner မှန်ရမယ် |
| Artifact | Commit SHA၊ API/web digest၊ SBOM၊ scan နဲ့ signature review ကို release record ဆီ ချိတ်ထားရမယ် |
| Data | [Phase 13](../13-recovery/README.md) က restore evidence၊ လက်ခံနိုင်တဲ့ RPO/RTO၊ မူရင်း app နဲ့ schema ကိုက်ညီမှု |
| Capacity | Disk၊ CPU၊ RAM၊ connection pool၊ peak traffic၊ rollback အတွက် အပိုနေရာစစ်ပါ |
| Access | App login၊ authorization၊ TLS termination၊ trusted proxy၊ DB/Redis ACL၊ least privilege နဲ့ secret rotation |
| Failure | ယခင် image နှစ်ခု pull ရမယ်။ Rollback owner၊ ရပ်မယ့်အခြေအနေ၊ ကြာချိန်နဲ့ အကြောင်းကြားမယ့်သူ သတ်မှတ်ပါ |

ဒီ project က single-host lab ဖြစ်ပြီး update ချိန် service ခဏပြတ်နိုင်တယ်။ Real service မှာ private backend၊ redundant ingress၊ အတည်ပြုထားတဲ့ DB HA၊ central logs၊ access control နဲ့ သီးသန့် backup ထပ်ပြင်ရမယ်။ `DB_IMAGE` နဲ့ `CACHE_IMAGE` ကို စစ်ပြီးသား digest ထားပါ။ App release တစ်ခုနဲ့ DB major version ကို တစ်ချိန်တည်း မပြောင်းပါနဲ့။

## ၂။ Registry မလိုတဲ့ Release rehearsal

[Phase 08](../08-multi-container/README.md) ရဲ့ lab project မှာလုပ်ပါ။ Phase 14 က scale ပြန်ချပြီးသား ဖြစ်ရမယ်။ ဒီနေရာမှာ image မပြောင်းဘဲ release label နဲ့ smoke check ပြောင်းပြီး မှားတဲ့ version ကို ခွဲတတ်အောင် စမ်းမယ်။

```bash
cd "$LEARN/project"
docker context show
docker compose ls
docker system df
df -h .
docker compose ps
bash smoke.sh
BASE=http://127.0.0.1:18080
BEFORE=$(curl -fsS "$BASE/api/tickets" | jq -er .tickets)
RELEASE=trial-2 docker compose up -d --no-build --no-deps --wait api
sleep 6
EXPECT_RELEASE=trial-2 bash smoke.sh
```

အောက်မှာ တမင်မှားတဲ့ release ကို စစ်မယ်။ Fail ရင် အရင် label ဆီပြန်ပြီး ticket count နှိုင်းပါ။ ဒီအချိန်မှာ တခြား ticket မထည့်ပါနဲ့။

```bash
if ! EXPECT_RELEASE=trial-3 bash smoke.sh; then
  RELEASE=lab docker compose up -d --no-build --no-deps --wait api
  sleep 6
  EXPECT_RELEASE=lab bash smoke.sh
fi
AFTER=$(curl -fsS "$BASE/api/tickets" | jq -er .tickets)
test "$BEFORE" = "$AFTER" && echo "Ticket count preserved"
```

## ၃။ Digest နှစ်စုံနဲ့ UAT deploy စမ်းမယ်

[Phase 12](../12-cicd/README.md) က အောင်မြင်တဲ့ main build နှစ်ခုရဲ့ `release.env` လိုတယ်။ မူရင်းအောင်မြင်ပြီးသားကို `.local/previous.env`၊ အသစ်ကို `.local/candidate.env` အဖြစ် သိမ်းပါ။ အခြားသူပေးတဲ့ env ဖိုင်ကို `source` နဲ့ မဖွင့်ပါနဲ့။ အစဉ်လိုက် `RELEASE=<40 hex>`၊ `API_IMAGE=<registry>/lab/api@sha256:...` နဲ့ `WEB_IMAGE=<registry>/lab/web@sha256:...` သုံးကြောင်းပဲ ပါရမယ်။ Artifact origin ကို သီးခြားစစ်ပါ။

ဒီ Lab ရဲ့ registry သုံးမယ်ဆိုရင် agent၊ deploy host နဲ့ registry တို့ဟာ VM တစ်လုံးထဲမှာ ရှိရမယ်။ VM ခွဲသုံးရင် အားလုံးက ရောက်နိုင်တဲ့ registry FQDN ကို Phase 12 မှာကတည်းက သတ်မှတ်ပါ။

```bash
cd "$LEARN/project"
export REGISTRY=localhost:15000
docker login "$REGISTRY"
docker compose ps db cache
bash deploy.sh .local/previous.env .local/previous.env
bash deploy.sh .local/candidate.env .local/previous.env
docker compose --env-file .local/active.env ps
curl -fsS http://127.0.0.1:18080/api/tickets | jq
```

ပထမ invocation က UAT စက်မှာ စစ်ထားတဲ့ baseline ကို တင်တာပါ။ အောင်မှ candidate ကို ဆက်တင်ပါ။ [deploy.sh](../project/deploy.sh) က manifest ပုံစံ၊ registry နဲ့ digest ကို စစ်တယ်။ Lock ယူပြီး image နှစ်စုံ ကြိုဆွဲတယ်။ ပြီးမှ `api` နဲ့ `web` နှစ်ခုသာ ပြန်တင်တယ်။ Health check မအောင်ရင် ဒါမှမဟုတ် smoke test သုံးကြိမ်စလုံး မအောင်ရင် ယခင် image နှစ်ခုဆီ ပြန်သွားတယ်။ App update ကို စမ်းဖို့ပဲ သုံးပါ။

- Preflight မှာ ရပ်ရင် တင်ထားတဲ့ service ကို မထိသေးဘူး။ Exit code တစ်ခုတည်းနဲ့ rollback ပြီးပြီလို့ မယူဆပါနဲ့။ Log၊ active manifest နဲ့ လက်ရှိ image ကို တိုက်စစ်ပါ။
- `Previous release restored` နဲ့ exit 1 ဆိုရင် candidate မအောင်ဘဲ rollback အောင်တယ်။ `Rollback failed` ထွက်ရင် traffic ကို ထိန်းပြီး ချက်ချင်း incident အဖြစ် ကိုင်တွယ်ပါ။
- နောက်တစ်ကြိမ် `up` လုပ်ရင် `docker compose --env-file .local/active.env up -d --no-build --wait` သုံးပါ။ Plain `up` က default lab tag ပြန်ရွေးနိုင်တယ်။ Registry session အသုံးပြီးရင် `docker logout "$REGISTRY"` လုပ်ပါ။

## ၄။ Incident တက်ရင် လိုက်စစ်မယ့်အစဉ်

```bash
date -u
docker compose ps -a
docker compose logs --timestamps --since 10m --tail 100 web api db cache
curl -i --max-time 10 http://127.0.0.1:18080/ready
docker compose exec -T web nginx -t
docker compose exec -T db pg_isready -U postgres -d helpdesk
docker compose exec -T cache redis-cli PING
docker stats --no-stream
```

| လက္ခဏာ | ပထမ စစ်ရန် | ပြန်ကောင်းကြောင်း အတည်ပြုရန် |
| --- | --- | --- |
| Connection refused | Host port၊ listener နဲ့ web status | Client ဘက်က TCP နဲ့ HTTP ပြန်ရ |
| 502 | NGINX log၊ API DNS နဲ့ listen port | Proxy ဖြတ်ပြီး `/ready` 200 |
| 503 | API dependency၊ DB grants၊ Redis၊ secret | `/ready` နဲ့ ticket read ပြန်ရ |
| 504 | Upstream response time၊ lock၊ CPU၊ pool | Load တူချိန် latency နဲ့ error rate ပြန်ကျ |
| Restart loop | Exit code၊ OOM flag၊ config၊ host logs | Restart count ထပ်မတိုးဘဲ healthy |
| Disk full | `df -h`၊ `df -i`၊ `docker system df -v` | Data volume မထိဘဲ space ပြန်ရ၊ write အောင် |

Log မျှဝေတဲ့အခါ token၊ cookie၊ DB URL နဲ့ internal address တွေ ဖယ်ပါ။ အခြေအနေ မသိသေးခင် volume prune လုပ်တာ၊ DB အသစ် initialize လုပ်တာကို ရှောင်ပါ။

## ၅။ လက်တွေ့စာမေးပွဲ

- [ ] သီးသန့် VM မှာ source ကနေ Helpdesk တင်ပြီး API မှ ticket သုံးခုထည့်ပါ။ SQL count နဲ့ တိုက်ပါ။
- [ ] API ရပ်ခြင်းနဲ့ Redis ရပ်ခြင်း နှစ်မျိုးကို သီးခြားစမ်းပြီး 502/503 ကွာခြားချက်ကို logs နဲ့ သက်သေပြပါ။
- [ ] Backup တစ်ခုကို isolated DB ထဲ ပြန်တင်ပြီး totals၊ duration နဲ့ မူရင်း DB မပြောင်းကြောင်း ပြပါ။
- [ ] Replica သုံးခုထိတိုးပြီး VM တစ်လုံးပျက်ရင် ဘာတွေကျန်မလဲ ရှင်းပါ။
- [ ] Version အမှားကို ဖမ်း၊ ယခင် release ပြန်တင်၊ ticket မပျောက်ကြောင်း စစ်ပါ။ Registry ရှိရင် image digest နှစ်စုံနဲ့ ထပ်စမ်းပါ။
- [ ] Incident စချိန်၊ user impact၊ root cause၊ ပြန်ကောင်းချိန်၊ တာဝန်ရှိသူနဲ့ နောက်တစ်ခါ ကာကွယ်မယ့်အချက်ကို မှတ်တမ်းတင်ပါ။

## လေ့ကျင့်ခန်း

အသစ်မှာ column တစ်ခု DROP လုပ်ပြီး အရင် API က အဲဒီ column ကို လိုနေသေးရင် image ပြန်ဆုတ်ရုံနဲ့ ရမလား။

<details><summary>အဖြေကြည့်ရန်</summary>

မရပါဘူး။ အရင်ဆုံး column အသစ်ထည့်၊ version နှစ်ခုလုံးနဲ့ ကိုက်အောင် ပြင်၊ data ဖြည့်ပြီး consumer တွေ ပြောင်းပြီးမှ အဟောင်းကို ဖယ်ပါ။ Rollback window ပြီးမှ destructive migration လုပ်ပါ။ ပြဿနာတက်ပြီးသားဆိုရင် ဒေတာအသစ်မဆုံးရှုံးအောင် forward fix သို့မဟုတ် recovery point ကို DB owner နဲ့ ရွေးချယ်ပါ။

</details>

## ဆက်ဖတ်ရန်

[Production Compose](https://docs.docker.com/compose/how-tos/production/) · [Deployment options](https://docs.docker.com/reference/cli/docker/compose/up/)

---

[← Phase 14](../14-ha/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Helpdesk Lab](../project/README.md)

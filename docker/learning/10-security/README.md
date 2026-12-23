[← Phase 09](../09-registry/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 11](../11-monitoring/README.md) →

# Phase 10 · Security & Hardening

Permission၊ resource limit၊ secrets နဲ့ OpenBao သုံးပုံကို စစ်နိုင်မယ်။

## Web service တစ်ခုရဲ့ လုပ်ပိုင်ခွင့် ဘယ်လောက် လိုသလဲ

API က request ဖတ်ပြီး database ထဲမှာ ticket ထည့်တယ်။ အဲဒီအတွက် host filesystem တစ်ခုလုံး၊ Docker socket ဒါမှမဟုတ် database administrator password မလိုပါဘူး။ [compose.yaml](../project/compose.yaml) ကို ဖွင့်ပြီး လက်တွေ့စစ်မယ်။

| ကာကွယ်မယ့်အရာ | ဒီ Lab မှာ သတ်မှတ်ထားပုံ | သတိထားရန် |
| --- | --- | --- |
| Process privilege | API က `node`၊ web က `nginx` | `privileged` နဲ့ Docker socket mount ကို ရှောင်ပါ |
| Filesystem | `read_only` နဲ့ `tmpfs` | ရေးရမယ့် path ကိုပဲ ခွင့်ပြုပါ |
| Kernel capabilities | `cap_drop: [ALL]`၊ `no-new-privileges` | App လိုအပ်ချက် ပေါ်မူတည်ပြီး စမ်းသပ်ပါ |
| Resource | API အတွက် 256 MiB၊ 0.75 CPU၊ 128 PIDs | ဒီကိန်းတွေက Lab တန်ဖိုးများပါ။ Load test ပြီးမှ production sizing လုပ်ပါ |
| Network | DB နဲ့ cache က `internal` network ထဲမှာ | အတွင်းက client ကိုလည်း ACL နဲ့ authentication လိုတယ် |

## Lab A · တားထားတဲ့အရာကို စစ်ပါ

```bash
cd "$LEARN/project"
docker compose up -d --wait
docker compose exec -T api id
docker compose exec -T web id
docker inspect "$(docker compose ps -q api)" --format '{{json .HostConfig}}' |
  jq '{ReadonlyRootfs,CapDrop,SecurityOpt,Memory,NanoCpus,PidsLimit,Privileged}'
docker compose exec -T api sh -c 'touch /tmp/probe && rm /tmp/probe'
docker compose exec -T api sh -c 'touch /app/probe'
```

နောက်ဆုံး command မှာ read-only သို့မဟုတ် permission error မျှော်လင့်ထားတယ်။ App directory ရေးလို့မရတာရဲ့ အကြောင်းကို `ReadonlyRootfs` နဲ့ UID နှစ်ခုတွဲစစ်ပါ။ Error တက်ရုံနဲ့ root အဖြစ် ပြောင်းမ run ပါနဲ့။

## Lab B · Password တန်ဖိုး မထုတ်ဘဲ စစ်မယ်

```bash
docker compose exec -T api sh -c 'test -r /run/secrets/db_app && test ! -e /run/secrets/db_admin && echo "scope OK"'
docker compose exec -T db psql -U postgres -d helpdesk -c \
  "SELECT has_table_privilege('desk_app','public.tickets','INSERT') AS can_insert,
          has_table_privilege('desk_app','public.tickets','DELETE') AS can_delete;"
git check-ignore .local/db_app .local/db_admin
```

`scope OK` နဲ့ SQL `t / f` ထွက်ရမယ်။ Compose local secrets က host ဖိုင်တွေကို read-only mount လုပ်ပေးတယ်။ Host disk encryption နဲ့ secret rotation ကို ကိုယ်တိုင်စီမံရမယ်။ ဒီ Lab မှာ parent directory `0700`၊ container UID မတူလို့ individual file ကို `0444` ထားတယ်။ Directory အပြင်ကို ဒီ permission နဲ့ မကူးပါနဲ့။

## Lab C · OpenBao ကနေ ရယူမယ်

ဒီအပိုင်းအတွက် သီးသန့် Lab OpenBao ရှိရမယ်။ Valid TLS၊ KV v2 `secret` mount နဲ့ `docker-lab` အောက်က သက်ဆိုင်ရာ path သာ အသုံးပြုခွင့်ရှိတဲ့ session ကို သုံးပါ။ Production path သို့မဟုတ် root token မသုံးပါနဲ့။ OpenBao မရှိသေးရင် Lab B ရဲ့ file secret နဲ့ ဆက်လုပ်နိုင်တယ်။

```bash
cd "$LEARN/project"
bao status
umask 077
KEY="docker-lab/desk-$(date +%s)"
bao kv put -mount=secret -cas=0 "$KEY" password=- < .local/db_app
tmp=$(mktemp .local/bao-check.XXXXXX)
bao kv get -mount=secret -field=password "$KEY" > "$tmp" &&
  test -s "$tmp" && cmp -s "$tmp" .local/db_app && echo 'Same secret'
rm -f -- "$tmp"
```

ဒီနမူနာက သီးသန့် Lab password ကို KV path အသစ်မှာ သိမ်းပြီး တန်ဖိုးမပြဘဲ တိုက်စစ်တာပါ။ `-cas=0` ကြောင့် key ရှိပြီးသားကို မရေးမိဘူး။ လုပ်ငန်းခွင်မှာ write session နဲ့ app အတွက် read-only identity ခွဲပါ။ App စချိန်မှာ agent သို့မဟုတ် deployment process က secret ကို ကန့်သတ်ထားတဲ့ file ဆီပေးပြီး expiry ကို စောင့်ကြည့်ပါ။

### Password ပြောင်းမယ်ဆိုရင်

1. App login အသစ်ကို ရှိပြီးသား app နဲ့ တူညီတဲ့ အနည်းဆုံး grants ပေးပါ။
2. Secret အသစ်ကို version ခွဲသိမ်းပြီး API instance အသစ်နဲ့ `/ready`၊ read နဲ့ test write စစ်ပါ။
3. Traffic ပြောင်းပြီး အဟောင်းသုံးနေတဲ့ session မကျန်မှ အရင် login ကို ပိတ်ပါ။ မအောင်ရင် အဟောင်းဘက် ပြန်လွှဲပါ။
4. Build မှာ private package token လိုရင် [BuildKit secret mount](https://docs.docker.com/build/building/secrets/) သုံးပါ။ `ARG`၊ `ENV` နဲ့ image layer ထဲ token မထည့်ပါနဲ့။

## လေ့ကျင့်ခန်း

`.local/db_app` ကို ပြောင်းပြီး API ပြန်တင်ရုံနဲ့ DB password အသစ် သုံးလို့ရမလား။

<details><summary>အဖြေကြည့်ရန်</summary>

မရပါဘူး။ PostgreSQL role ရဲ့ password က DB ထဲမှာ ရှိပြီးသားပါ။ Secret file ပြောင်းတာနဲ့ role မပြောင်းဘူး။ Mounted file အစားထိုးထားရင် container ပြန်ဆောက်ဖို့လည်း လိုနိုင်တယ်။ အရင် credential ကို ပြန်ယူနိုင်အောင် ထားပြီး staged rotation လုပ်ပါ။

</details>

## ဆက်ဖတ်ရန်

[Docker security](https://docs.docker.com/engine/security/) · [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/) · [OpenBao KV](https://openbao.org/docs/commands/kv/get/)

---

[← Phase 09](../09-registry/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 11](../11-monitoring/README.md) →

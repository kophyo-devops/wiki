[← Phase 12](../12-cicd/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 14](../14-ha/README.md) →

# Phase 13 · Backup & Disaster Recovery

Database သီးသန့်တစ်ခုထဲ restore ပြီး data နဲ့ ကြာချိန်ကို တိုင်းနိုင်မယ်။

## Backup ဖိုင် ရလာပြီ။ Ticket ဘယ်နှခု ပြန်ယူနိုင်လဲ

**RPO** က ဖြစ်ရပ်တစ်ခုမှာ ဘယ်လောက်ကြာတဲ့ data ကို ဆုံးရှုံးနိုင်သလဲဆိုတဲ့ ရည်မှန်းချက်ပါ။ **RTO** က service ပြန်အသုံးပြုနိုင်ဖို့ အချိန် ဘယ်လောက်ပေးနိုင်လဲဆိုတဲ့ ရည်မှန်းချက်ပါ။

ဥပမာ 09:00 က DB backup အောင်တယ်။ 09:40 မှာ host ပျက်ပြီး 10:05 မှာ service ပြန်ရတယ်။ အခြား recovery source မရှိရင် data ၄၀ မိနစ်စာအထိ ဆုံးရှုံးနိုင်ပြီး downtime ၂၅ မိနစ် ရှိတယ်။ RPO ၁၅ မိနစ်၊ RTO ၃၀ မိနစ် သတ်မှတ်ထားရင် data ဘက်က မပြည့်မီဘူး။

```mermaid
flowchart TD
    S[("Source DB")] -->|"pg_dump -Fc"| D["Archive + reference totals"]
    D --> C["Checksum"]
    C --> O["Encrypted off-host storage"]
    C --> T[("Isolated restore DB")]
    T --> V{"Totals + write test OK?"}
    V -->|Yes| E["Record time and evidence"]
    V -->|No| F["Keep source unchanged"]
```

## Lab A · Ticket ဖန်တီးပြီး backup ယူမယ်

သီးသန့် Lab မှာ Phase 08 service လေးခု ရှိနေဖို့လိုတယ်။ ဒီစမ်းသပ်ချက်မှာ browser ကနေလည်း ထပ်မရေးပါနဲ့။ `pg_dump` ကိုယ်တိုင် consistent snapshot ယူနိုင်တယ်။ ဒီမှာ writer ရပ်တာက backup မတိုင်ခင်နဲ့ ပြီးချိန် count နှိုင်းဖို့ပါ။

```bash
cd "$LEARN/project"
docker compose up -d --wait
curl -fsS -X POST http://127.0.0.1:18080/api/tickets | jq
docker compose stop web api
BACKUP=$(bash backup.sh) && printf 'Archive directory = %s\n' "$BACKUP"
docker compose up -d --wait --wait-timeout 90
```

[backup.sh](../project/backup.sh) က DB running ထားပြီး SQL count၊ max(id) နဲ့ sum(id) ကို ယူတယ်။ Dump ကို custom format ထုတ်ပြီး `pg_restore -l` နဲ့ archive catalog ဖတ်တယ်။ ရလဒ်ပြောင်းနေသေးရင် script ရပ်မယ်။ Backup မအောင်လည်း app ပြန်ဖွင့်ပြီး စစ်ပါ။ `SHA256SUMS` ရှိမှ ဆက်လုပ်ပါ။

```bash
test -f "$BACKUP/SHA256SUMS" && cat "$BACKUP/expected.txt"
head -n 20 "$BACKUP/catalog.txt"
(cd "$BACKUP" && sha256sum -c SHA256SUMS)
```

## Lab B · သီးခြား DB ထဲမှာ ပြန်တင်မယ်

```bash
curl -fsS -X POST http://127.0.0.1:18080/api/tickets | jq
bash restore-check.sh "$BACKUP"
docker compose exec -T db psql -U postgres -d helpdesk -Atc 'SELECT count(*) FROM public.tickets;'
bash smoke.sh
```

[restore-check.sh](../project/restore-check.sh) က မူရင်း DB သုံးနေတဲ့ image ID ကိုယူပြီး network ဖြုတ်ထားတဲ့ container အသစ်တစ်ခုနဲ့ စစ်တယ်။ 256 MiB tmpfs က ဒီ Lab အသေးအတွက်ပါ။ `Restore OK` မှာ archive ထဲက totals နဲ့ စမ်းသပ်ချိန် ပေါ်မယ်။ မူရင်း DB မှာတော့ backup အပြီးထည့်ထားတဲ့ ticket တစ်ခု ပိုနေရမယ်။

- `--no-owner --no-privileges` နဲ့ restore လုပ်လို့ ဒီစမ်းသပ်ချက်က object နဲ့ data ကိုသာ စစ်တယ်။ Production မှာ roles၊ grants၊ extension၊ sequence၊ application login နဲ့ business records တွေပါ ပြန်စစ်ပါ။
- Script က sequence နဲ့ test insert ကို transaction ထဲမှာ စမ်းပြီး rollback လုပ်တယ်။ စမ်းပြီးရင် ယာယီ container ကို ရှင်းတယ်။ Source volume ကို လုံးဝမချိတ်ပါဘူး။
- Script ပြတဲ့ကြာချိန်မှာ VM အသစ်ပြင်ချိန်၊ off-site download၊ DNS/LB ပြောင်းချိန်နဲ့ user validation မပါဘူး။ Incident စချိန်ကနေ service ပြန်ရချိန်အထိ သီးခြားတိုင်းပါ။

## Lab C · Archive ပျက်တာ ဖမ်းနိုင်လား

စမ်းသပ်ဖို့ copy တစ်ခုကိုပဲ တမင်ပြောင်းပါ။ မူရင်း backup ကို ဆက်ထားပါ။

```bash
BAD=$(mktemp -d)
cp "$BACKUP/db.dump" "$BACKUP/expected.txt" "$BACKUP/SHA256SUMS" "$BAD/"
printf X >> "$BAD/db.dump"
bash restore-check.sh "$BAD"
```

`FAILED` ပြပြီး restore မစခင် ရပ်ရမယ်။ Checksum က မတော်တဆ file ပျက်တာကို သိနိုင်တယ်။ Backup နဲ့ checksum နှစ်ခုလုံးကို တစ်ယောက်တည်း ပြင်လို့ရရင် အရင်းအမြစ် ယုံကြည်ရမှုကို သီးခြားစစ်ဖို့ လိုတယ်။

## Production recovery အစဉ်

1. နောက်ထပ် data မပျက်ဖို့ write လမ်းကြောင်းကို ထိန်းပြီး မူရင်း disk ကို ထိန်းသိမ်းပါ။ လက်ခံနိုင်တဲ့ recovery point ရွေးပါ။
2. သီးခြားစက်မှာ PostgreSQL version၊ extensions၊ roles၊ data နဲ့ grants ပြန်တင်ပါ။ ယုံကြည်ရတဲ့ archive ကိုသာ သုံးပါ။
3. App secret၊ connection string၊ schema version နဲ့ business totals စစ်ပါ။ Read-only စမ်းပြီးမှ test write နဲ့ smoke check လုပ်ပါ။
4. ပင်မ writer တစ်ခုတည်းရှိကြောင်း စစ်ပြီး traffic ပြန်လွှဲပါ။ နောက်မှ ရောက်လာတဲ့ transaction တွေကို ဘယ်လိုညှိမလဲ မှတ်တမ်းတင်ပါ။
5. Backup ကို သီးခြား failure domain မှာ encrypt လုပ်သိမ်းပါ။ Retention၊ access၊ restore drill နဲ့ last-success alert သတ်မှတ်ပါ။ ဒီ Lab script က off-host copy မလုပ်ပေးပါဘူး။

## လေ့ကျင့်ခန်း

တစ်ရက်တစ်ကြိမ် dump နဲ့ RPO ၅ မိနစ်ရနိုင်မလား။

<details><summary>အဖြေကြည့်ရန်</summary>

မလုံလောက်ပါဘူး။ Base backup နဲ့ WAL archiving/streaming စနစ်၊ အဲဒီစနစ်ရဲ့ lag alert နဲ့ point-in-time restore စမ်းသပ်ချက်တွေ ထပ်လိုမယ်။ Replica ဆီကို မတော်တဆ DELETE လည်း လိုက်သွားနိုင်တာကြောင့် သတ်မှတ်ချိန်ကို ပြန်သွားနိုင်တဲ့ backup ထားရမယ်။

</details>

## ဆက်ဖတ်ရန်

[pg_dump](https://www.postgresql.org/docs/17/app-pgdump.html) · [pg_restore](https://www.postgresql.org/docs/17/app-pgrestore.html) · [WAL archive](https://www.postgresql.org/docs/17/continuous-archiving.html)

---

[← Phase 12](../12-cicd/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 14](../14-ha/README.md) →

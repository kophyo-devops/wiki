# PostgreSQL အတွက် health-check, replication node နှင့် Patroni တို့ အား maintaince လုပ်ရန် Command များ -

PostgreSQL တင်ထားတဲ့ ဘယ် VM က leader ဖြစ်နေလဲ? ဆိုတာကို စစ်ရန် db node တွင် run ပါ -

```bash
sudo -u postgres patronictl \
  -c /etc/patroni/config.yml \
  list
```

Streaming replication တကယ်ရှိမရှိစစ်ရန် - 

Leader မှာ စစ်ပေးရပါမယ် -

```bash
sudo -u postgres psql -x -c "
SELECT
    application_name,
    client_addr,
    state,
    sync_state,
    sent_lsn,
    write_lsn,
    flush_lsn,
    replay_lsn,
    pg_size_pretty(pg_wal_lsn_diff(sent_lsn, replay_lsn)) AS replay_lag
FROM pg_stat_replication;
"
```

**[EXPECTED:]**

```Plain text
[ RECORD 1 ]----+------------
application_name | coobs-db-02
client_addr      | 10.2.12.9
state            | streaming
sync_state       | async
sent_lsn         | 0/50003D8
write_lsn        | 0/50003D8
flush_lsn        | 0/50003D8
replay_lsn       | 0/50003D8
replay_lag       | 0 bytes

-[ RECORD 2 ]----+------------
application_name | coobs-db-03
client_addr      | 10.2.12.10
state            | streaming
sync_state       | async
sent_lsn         | 0/50003D8
write_lsn        | 0/50003D8
flush_lsn        | 0/50003D8
replay_lsn       | 0/50003D8
replay_lag       | 0 bytes
```

Replica roles ကိုလည်းစစ်ဆေးရန် - 

```bash
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```

Output -
```Plain text
t
```

Output -
```Plain text
f
```

`t` `f`

` f = Primary `, ` t = Replica ` ပါ။

## data replicate ဖြစ်မဖြစ် test လုပ်ချင်ရင်

Leader မှာ -

```bash
sudo -u postgres psql
```

ပြီးရင် -

```bash
CREATE DATABASE replication_test;
```

\q နဲ့ ထွက်မယ် -

```SQL
\q
```

DB02 Replica node မှာ -

```bash
sudo -u postgres psql -lqt | grep replication_test
```

DB03 Replica node မှာလည်း -

```bash
sudo -u postgres psql -lqt | grep replication_test
```

နှစ်လုံးလုံးမှာ replication_test ပေါ်ရင် database creation ကိုပါ replicate လုပ်ထားပါတယ်။

စမ်းထားတဲ့ test DB ကို ဖျက်ချင်ရင် Leader (Primary) node ပေါ်မှာပဲ ဖျက်ပါ။ Replica node တွေမှာ auto ပျက်ပါတယ်။

```bash
sudo -u postgres psql -c "DROP DATABASE replication_test;"
```

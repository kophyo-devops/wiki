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
application_name | coobs-db-02
client_addr      | 10.2.12.9
state            | streaming
sync_state       | async
replay_lag       | 0 bytes

application_name | coobs-db-03
client_addr      | 10.2.12.10
state            | streaming
sync_state       | async
replay_lag       | 0 bytes
```

**[EXPECTED]**
<p>-[ RECORD 1 ]----+------------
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
replay_lag       | 0 bytes</p>
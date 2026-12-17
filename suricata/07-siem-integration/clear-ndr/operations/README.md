# 05 — Operations, Monitoring, Backup & Recovery

[Clear NDR မာတိကာ](../README.md) · [Production](../production/README.md)

## 1. Daily health checks

Instance config parent directory မှာ run ပါ။

~~~bash
stamusctl version
stamusctl config version
stamusctl compose ps
stamusctl compose logs --since 1h --tail 100
docker stats --no-stream
free -h
df -h
~~~

Service startup, last event timestamp, UI login, index ingestion delay, queue backlog, CPU/RAM/disk, kernel drops ကို စစ်ပါ။ EVE logs path ကို actual mount နဲ့ verify လုပ်ပါ။

~~~bash
sudo tail -n 2000 config/containers-data/suricata/logs/eve.json |
  jq -c 'select(.event_type=="stats") | .stats.capture'
stamusctl compose exec postgres pg_isready
~~~

OpenSearch cluster health/indices ကို service-internal authorized client (actual TLS/auth configuration အတိုင်း) မှ _cluster/health, _cat/indices ဖြင့် စစ်ပါ။ Single-node yellow သည် replica allocation ကြောင့် ဖြစ်နိုင်ပေမယ့် red/unassigned primary ကို အရေးယူပါ။ Counter delta နဲ့ PPS ကို time interval အလိုက်တွက်ပါ။ Detection gap နဲ့ disk saturation alert ကို external monitoring system ဆီပို့ပါ။

## 2. Monitoring stack (optional)

Approved template version မှာ keys ရှိကြောင်း စစ်ပြီး UAT first:

~~~bash
stamusctl compose update --version 1.2.1 \
  otel.enabled=true grafana.enabled=true victoriametrics.enabled=true
~~~

Generated manifest ကို review လုပ်ပြီး credentials rotate, Grafana/OTel/VictoriaMetrics direct ports ပိတ်ကြောင်း verify ပါ။ Docker socket mount risk ကို review ပါ။ Production upgrade နဲ့ တပြိုင်နက် enable မလုပ်ပါနှင့်။ Apply/start နောက် /grafana/ မှ dashboards စစ်ပါ။

## 3. Backup & restore

Backup အမျိုးအစား: config/secret metadata, Scirius PostgreSQL application data, OpenSearch snapshot, Arkime metadata/PCAP where needed, saved dashboards, rules, TLS certs/keys, registry image digests. All backups encrypted and off-host; access limited. Database live files ကို tar ရိုက်ရုံနဲ့ consistent backup မဖြစ်နိုင်ပါ။

Online backup အတွက် PostgreSQL logical backup နှင့် OpenSearch repository snapshot ကို actual release authentication/paths အတိုင်း သုံးပါ။ Snapshot completion, restore compatibility, off-host copy, retention စစ်ပါ။ ဥပမာ PostgreSQL service name postgres ဖြစ်ကြောင်း အတည်ပြုပြီး actual user/database names ကို စစ်ပါ။

~~~bash
umask 077
mkdir -p "$HOME/clearndr-backups"
stamusctl compose exec -T postgres pg_dumpall -U postgres > "$HOME/clearndr-backups/postgres.sql"
test -s "$HOME/clearndr-backups/postgres.sql"
~~~

pg_dumpall မှ role credentials hashes/sensitive data ပါနိုင်လို့ encrypt ပါ။ OpenSearch snapshot repository configuration ကို organization storage ပေါ်မှာ တည်ဆောက်ပြီး authorized API မှ PUT _snapshot/repository/snapshot-name, GET status စစ်ပါ။ Repository name/path/credentials ကို actual environment အတိုင်း provision လုပ်ပါ။ ဒီ guide မှာ generic unsafe unauthenticated backend endpoint မဖွင့်ပါ။

Cold backup fallback (approved outage): running mounts/named volumes အားလုံး inventory လုပ်ပြီး stop without deleting volumes. External OpenSearch data disk, named volumes, certs/keys နဲ့ configuration directory အကုန် consistent backup လုပ်ပါ။ Example config directory archive only:

~~~bash
stamusctl compose down
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
sudo tar -C "$PWD" -czf "$HOME/clearndr-backups/config-$STAMP.tar.gz" config
sudo chmod 600 "$HOME/clearndr-backups/config-$STAMP.tar.gz"
sudo sha256sum "$HOME/clearndr-backups/config-$STAMP.tar.gz"
~~~

ဒီ tar command က external volumes အကုန် မပါနိုင်ပါ။ Full backup မပြီးမချင်း ပြီးပြီ မယူဆပါနှင့်။ Backup permissions tighten, encrypt, off-host copy ပြီး approved restart:

~~~bash
stamusctl compose up -d
stamusctl compose ps
~~~

Restore: separate isolated VM, same CLI/template/digests, restore config and all volume/snapshot data, file ownership and permissions, credentials/cert trust. Verify database health, historical event search, UI login, rule count, new alert, RTO/RPO. Production ကို blind restore မလုပ်ပါနှင့်။

## 4. Upgrade / rollback

Candidate template release notes + CLI compatibility + DB/index migrations ကို ဖတ်ပါ။ UAT restore copy ပေါ်မှာ test လုပ်ပါ။

~~~bash
stamusctl compose update --help
# replace with reviewed exact version
stamusctl compose update --version 1.2.1
# review generated Compose / config diff before bringing services up
stamusctl compose up -d
stamusctl compose ps
~~~

Example version က upgrade target recommendation မဟုတ်ပါ။ Actual candidate version အစားထိုးပါ။ Template update က configuration overwrite လုပ်နိုင်လို့ generated manifest, credentials, port exposure, data paths, rule settings ကို ပြန်စစ်ပါ။

Rollback triggers: sensor capture fail, migration error, invalid TLS, alert loss, data loss, CPU/RAM/drops/disk threshold breach. Stop affected services; preserve failed release evidence; restore previous approved CLI/template/config/digests and consistent database/index backups (migration backwards compatibility ကို အတည်ပြုပါ)။ Old image tag ပြန်တင်ရုံနဲ့ migration rollback မဖြစ်နိုင်ပါ။ Recovery ပြီး detection + UI + data search + rules identity စစ်ပြီး incident record ဖြည့်ပါ။

## 5. Troubleshooting

| Symptom | စစ်ရန် |
|---|---|
| Browser UI မတက် | NGINX logs, published port, DNS, firewall, TLS |
| 502/503 | Scirius/DB/worker readiness, dependencies, startup jobs |
| No traffic | Monitor NIC, SPAN/TAP, vSwitch, stats counters |
| Traffic ရှိ alert မရှိ | Rules loaded, HOME_NET, time range, SID, benign traffic |
| EVE ရှိ UI မပေါ် | Ingestion service, queue, index health, timestamp/timezone |
| OpenSearch OOM | Heap, host available RAM, disk watermark, vm.max_map_count |
| Arkime packet မတွေ့ | PCAP capture enabled?, retention, storage, session link |
| TLS invalid | SAN/chain, expiry, NGINX mount, client CA trust |
| Windows capture fail | Docker Desktop namespace limitation; Linux VM / PCAP |
| Rule update fail | Source reachability, license, ruleset build/reload, config test |

~~~bash
stamusctl compose logs --tail 100 nginx
stamusctl compose logs --tail 100 scirius
stamusctl compose logs --tail 100 opensearch
stamusctl compose logs --tail 100 suricata
~~~

Actual service names ကို stamusctl compose ps --services ဖြင့် စစ်ပါ။ Logs မှ secrets/sensitive IP/URL ကို redact ပြီးမှ support ဆီပို့ပါ။ Reset, down -v, rm config, disable authentication/TLS တို့ကို troubleshooting shortcut အဖြစ် မသုံးပါနှင့်။

## 6. Schedule & handover

Daily — sensor health, alert queue, ingest lag, packet drops, storage. Weekly — rule candidate review, false-positive tuning, backup integrity. Monthly — restore drill, certificate expiry, access review, security patch review, capacity. Change window — approved version/rules, backup, recovery procedure, incident communication.

Sources: [Troubleshooting](https://docs.clearndr.io/docs/guides/troubleshoot/) · [Common operations](https://docs.clearndr.io/docs/start/common-operations/) · [Monitoring setup](https://docs.clearndr.io/docs/guides/monitoring-setup/).

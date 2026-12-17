![PostgreSQL logo](../assets/project-logos/postgresql.svg)

# PostgreSQL 17 + Patroni 3-Node Installation & Configuration

PostgreSQL 17၊ Patroni၊ replication၊ failover နဲ့ HAProxy integration အတွက် 3-node high-availability deployment လမ်းညွှန်။


## မာတိကာ (Table of Contents)

- [1. Hostname verify](#toc-section-1)
- [2. NTP / Time synchronization verify](#toc-section-2)
- [3. Host resolution](#toc-section-3)
- [4. PostgreSQL PGDG Repository](#toc-section-4)
- [5. Disable Default PostgreSQL Cluster](#toc-section-5)
- [6. Install Patroni Dependencies](#toc-section-6)
- [7. Prepare Patroni Directories](#toc-section-7)
- [8. Patroni Configuration](#toc-section-8)
- [9. Validate Patroni Configuration](#toc-section-9)
- [10. Create Patroni systemd Service](#toc-section-10)
- [11. Bootstrap First PostgreSQL Node](#toc-section-11)
- [12. Start Replica Nodes](#toc-section-12)
- [13. PostgreSQL Replication Verification](#toc-section-13)
- [14. Data Replication Test](#toc-section-14)
- [15. Patroni REST API Verification](#toc-section-15)
- [16. Patroni Cluster Status Commands](#toc-section-16)
- [17. Planned Switchover Test](#toc-section-17)
- [18. Automatic Failover Test](#toc-section-18)
- [19. Verify pg_rewind](#toc-section-19)
- [20. HAProxy Integration](#toc-section-20)
- [21. PostgreSQL Connection Test Through HAProxy](#toc-section-21)
- [22. Firewall Ports](#toc-section-22)
- [23. Service Verification](#toc-section-23)
- [24. Health Check Checklist](#toc-section-24)
- [25. Useful Troubleshooting Commands](#toc-section-25)
- [26. Important Operational Rules](#toc-section-26)
- [27. Security Recommendations](#toc-section-27)
- [28. Backup Reminder](#toc-section-28)
- [29. Final Cluster Architecture](#toc-section-29)
- [30. Final Validation](#toc-section-30)

<a name="toc-section-1"></a>

## 1. Hostname verify
အောက်က command တွေကို DB01, DB02, DB03 သုံးလုံးလုံး မှာလုပ်ပါမယ် -

Hostname verify

```bash
hostname verify
```

DB1 မှာ - 

```bash
coobs-db-01
10.2.12.8/27
```

DB2 မှာ - 

```bash
coobs-db-02
10.2.12.9/27
```

DB3 မှာ - 

```bash
coobs-db-03
10.2.12.10/27
```

Host name မှန်ကန်လို့ ပါတယ်။ အကယ်၍ မမှန်လျှင် -
DB1 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-01
```
DB2 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-02
```
DB3 မှာ
```bash
sudo hostnamectl set-hostname coobs-db-03
```
အဲ့လို ပြင်ပါ။

<a name="toc-section-2"></a>

## 2. NTP / Time synchronization verify

Database replication ဆိုတာ data တွေကို အချိန်နှင့် တပြေးညီ replica server တွေထံ data တွေ backup သိမ်းတဲ့ process ကို လုပ်တာ ဖြစ်တဲ့ အတွက် vm တစ်လုံးနှင့် တစ်လုံးရဲ့ အချိန်တွေဟာ တူညီနေဖို့ လိုပါမယ် အဲ့အတွက် ntp server ကို infra တိုင်းမှာ သုံးကြပါတယ်။ ကျွန်တော်တို့ရဲ့  Infra မှာ တော့ Ubuntu server ပေါ်မှာ chrony ဆိုတဲ့ package ကို သုံးပြီး NTP service ကို run သွားမှာ ဖြစ်ပါတယ်။ NTP server, client တွေရဲ့ installation , configuration ပြုလုပ်ပုံကိုတော့ ဒီမှာတော့ အသေးစိတ်မပြောတော့ပါဘူး။ [chrony](../chrony/Readme.md) မှာ တစ်ချက် ကြည့်ပေးပါ။

<a name="toc-section-3"></a>

## 3. Host resolution

Internal DNS မှာ record တွေရှိရင် /etc/hosts မလိုပါဘူး။

မရှိသေးရင် DB node သုံးလုံးမှာ -

```bash
sudo nano /etc/hosts
```

ထည့်ပါ -

```Plain text
10.2.12.6   coobs-db-lb-01
10.2.12.7   coobs-db-lb-02

10.2.12.8   coobs-db-01
10.2.12.9   coobs-db-02
10.2.12.10  coobs-db-03

10.2.12.11  coobs-etcd-01
10.2.12.12  coobs-etcd-02
10.2.12.13  coobs-etcd-03
```

Please check -

```bash
getent hosts coobs-db-01
getent hosts coobs-db-02
getent hosts coobs-db-03

getent hosts coobs-etcd-01
getent hosts coobs-etcd-02
getent hosts coobs-etcd-03
```

<a name="toc-section-4"></a>

## 4. PostgreSQL PGDG Repository

DB node သုံးလုံးမှာ run ပါ။

အရင် repo အဟောင်းရှိရင်ရှင်းပါ -
```bash
sudo rm -f /etc/apt/sources.list.d/pgdg.list
sudo rm -f /etc/apt/sources.list.d/pgdg.sources
```
လိုအပ်တာ install -

```bash
sudo apt update
sudo apt install -y curl ca-certificates postgresql-common
```


PGDG key directory
```bash
sudo install -d /usr/share/postgresql-common/pgdg
```

Key download -
```bash
sudo curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
  --fail \
  https://www.postgresql.org/media/keys/ACCC4CF8.asc
```

Key verify -
```bash
gpg --show-key /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
```

Fingerprint အဆုံးပိုင်းမှာ -

**[EXPECTED]**
> `7FCC7D46ACCC4CF8`</br>
>

ပါရပါမယ်။

PostgreSQL official documentation ကလည်း ဒီ key + .sources method ကိုအသုံးပြုထားပါတယ်။ [PostgreSQL +1](https://www.postgresql.org/download/linux/ubuntu/?utm_source=chatgpt.com)

Repository -
```bash
sudo tee /etc/apt/sources.list.d/pgdg.sources > /dev/null <<'EOF'
Types: deb
URIs: https://apt.postgresql.org/pub/repos/apt
Suites: resolute-pgdg
Architectures: amd64
Components: main
Signed-By: /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
EOF
```

Check -

```bash
cat /etc/apt/sources.list.d/pgdg.sources
```

Finished - 
```bash
sudo apt update
```

Now -

**[EXPECTED]**
> `NO_PUBKEY`</br>
>

<a name="toc-section-5"></a>

## 5. Disable Default PostgreSQL Cluster

ဒီအပိုင်းက အရမ်းအရေးကြီးပါတယ်။

Ubuntu/Debian PostgreSQL package ကို install လုပ်တဲ့အခါ `17/main` ဆိုတဲ့ standalone PostgreSQL cluster အလိုအလျောက်ဖန်တီးနိုင်ပါတယ်။

Patroni သုံးမှာဖြစ်တဲ့အတွက် standalone cluster ကို မသုံးပါဘူး။ PostgreSQL data directory ကို Patroni ကနေ bootstrap လုပ်ပါမယ်။

အရင်ဆုံး PostgreSQL 17 ကို install လုပ်ပါ။

DB node သုံးလုံးလုံးမှာ -

```bash
sudo apt install -y postgresql-17 postgresql-client-17
```

Version စစ်ပါ။

```bash
psql --version
```

Expected:

```text
psql (PostgreSQL) 17.x
```

PostgreSQL binary ကိုလည်း စစ်ပါ။

```bash
/usr/lib/postgresql/17/bin/postgres --version
```

Created cluster ရှိမရှိ စစ်ပါ။

```bash
pg_lsclusters
```

ဥပမာ -

```text
Ver Cluster Port Status Owner    Data directory              Log file
17  main    5432 online postgres /var/lib/postgresql/17/main ...
```

`17/main` cluster ရှိနေပါက stop လုပ်ပါ။

```bash
sudo systemctl stop postgresql
```

ပြီးရင် default cluster ကို ဖျက်ပါ။

```bash
sudo pg_dropcluster --stop 17 main
```

ပြန်စစ်ပါ။

```bash
pg_lsclusters
```

Expected:

```text
No PostgreSQL clusters exist
```

သို့မဟုတ် empty output ဖြစ်ရပါမယ်။

PostgreSQL service ကို disable လုပ်ထားနိုင်ပါတယ်။

```bash
sudo systemctl disable postgresql
```

Patroni က PostgreSQL process ကို control လုပ်သွားမှာဖြစ်တဲ့အတွက် PostgreSQL standalone service ကို manually start မလုပ်ရပါ။

---

<a name="toc-section-6"></a>

## 6. Install Patroni Dependencies

DB node သုံးလုံးလုံးမှာ လိုအပ်တဲ့ package တွေ install လုပ်ပါ။

```bash
sudo apt update
sudo apt install -y \
  python3 \
  python3-pip \
  python3-venv \
  python3-psycopg2 \
  python3-yaml \
  python3-requests \
  curl \
  jq
```

Patroni ကို Python virtual environment ထဲမှာ install လုပ်ပါမယ်။

```bash
sudo mkdir -p /opt/patroni
sudo python3 -m venv /opt/patroni/venv
```

Patroni + etcd3 support ကို install လုပ်ပါ။

```bash
sudo /opt/patroni/venv/bin/pip install --upgrade pip
sudo /opt/patroni/venv/bin/pip install "patroni[etcd3]" psycopg2-binary
```

Version စစ်ပါ။

```bash
/opt/patroni/venv/bin/patroni --version
```

`patronictl` ကိုလည်း စစ်ပါ။

```bash
/opt/patroni/venv/bin/patronictl version
```

---

<a name="toc-section-7"></a>

## 7. Prepare Patroni Directories

DB node သုံးလုံးလုံးမှာ Patroni configuration directory နဲ့ PostgreSQL data directory တည်ဆောက်ပါ။

```bash
sudo mkdir -p /etc/patroni
sudo mkdir -p /var/lib/postgresql/17/patroni
```

Ownership ကို `postgres` user ကိုပေးပါ။

```bash
sudo chown -R postgres:postgres /var/lib/postgresql
```

Permission:

```bash
sudo chmod 700 /var/lib/postgresql/17/patroni
```

Patroni configuration directory ကို root owner ထားပါ။

```bash
sudo chown root:root /etc/patroni
sudo chmod 755 /etc/patroni
```

---

<a name="toc-section-8"></a>

## 8. Patroni Configuration

Patroni configuration file ကို node တစ်လုံးစီမှာ သီးသန့်သုံးပါမယ်။

Repository မှာ -

```text
postgresql/config/
├── coobs-db-01.yml
├── coobs-db-02.yml
└── coobs-db-03.yml
```

ရှိပါမယ်။

### DB01

```bash
sudo cp coobs-db-01.yml /etc/patroni/config.yml
```

### DB02

```bash
sudo cp coobs-db-02.yml /etc/patroni/config.yml
```

### DB03

```bash
sudo cp coobs-db-03.yml /etc/patroni/config.yml
```

Configuration file permission:

```bash
sudo chown postgres:postgres /etc/patroni/config.yml
sudo chmod 600 /etc/patroni/config.yml
```

အရေးကြီးတာက Git repository ထဲမှာ production password ကို plaintext နဲ့ မသိမ်းရပါ။

Configuration template မှာ placeholder အနေနဲ့ -

```yaml
password: "<PATRONI_API_PASSWORD>"
```

```yaml
password: "<POSTGRES_SUPERUSER_PASSWORD>"
```

```yaml
password: "<REPLICATION_PASSWORD>"
```

```yaml
password: "<REWIND_PASSWORD>"
```

ဆိုပြီးသာထားသင့်ပါတယ်။

Production server ပေါ်မှာ deployment လုပ်တဲ့အချိန်မှ actual secret ကို ထည့်ပါ။

---

<a name="toc-section-9"></a>

## 9. Validate Patroni Configuration

DB node သုံးလုံးလုံးမှာ config ကို validate လုပ်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patroni \
  --validate-config \
  /etc/patroni/config.yml
```

Error မရှိရပါ။

etcd cluster connectivity ကိုလည်း စစ်ပါ။

```bash
curl http://10.2.12.11:2379/health
curl http://10.2.12.12:2379/health
curl http://10.2.12.13:2379/health
```

Expected:

```json
{"health":"true"}
```

Node တစ်လုံးချင်းစီက etcd node သုံးလုံးလုံးရောက်ရပါမယ်။

Port test:

```bash
nc -zv 10.2.12.11 2379
nc -zv 10.2.12.12 2379
nc -zv 10.2.12.13 2379
```

---

<a name="toc-section-10"></a>

## 10. Create Patroni systemd Service

DB node သုံးလုံးလုံးမှာ -

```bash
sudo nano /etc/systemd/system/patroni.service
```

အောက်က config ကိုထည့်ပါ။

```ini
[Unit]
Description=Patroni PostgreSQL High Availability
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=postgres
Group=postgres
ExecStart=/opt/patroni/venv/bin/patroni /etc/patroni/config.yml
ExecReload=/bin/kill -HUP $MAINPID
KillMode=process
TimeoutSec=30
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

systemd reload:

```bash
sudo systemctl daemon-reload
```

Enable Patroni:

```bash
sudo systemctl enable patroni
```

ဒီအချိန်မှာ node သုံးလုံးလုံးကို တစ်ပြိုင်နက် start မလုပ်သေးပါနဲ့။

DB01 ကိုအရင် bootstrap လုပ်ပါမယ်။

---

<a name="toc-section-11"></a>

## 11. Bootstrap First PostgreSQL Node

DB01 မှာ Patroni ကို start လုပ်ပါ။

```bash
sudo systemctl start patroni
```

Status စစ်ပါ။

```bash
sudo systemctl status patroni
```

Log ကို realtime ကြည့်ချင်ရင် -

```bash
sudo journalctl -u patroni -f
```

Patroni REST API ကို စစ်ပါ။

```bash
curl http://127.0.0.1:8008/patroni
```

Cluster information ကိုကြည့်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected:

```text
+ Cluster: coobs-postgresql ----------------+
| Member      | Host      | Role   | State   |
+-------------+-----------+--------+---------+
| coobs-db-01 | 10.2.12.8 | Leader | running |
+-------------+-----------+--------+---------+
```

DB01 က `Leader` ဖြစ်ရပါမယ်။

PostgreSQL process ကို စစ်ပါ။

```bash
ps -ef | grep postgres
```

Port စစ်ပါ။

```bash
sudo ss -lntp | grep 5432
```

---

<a name="toc-section-12"></a>

## 12. Start Replica Nodes

DB01 က Leader အဖြစ် running ဖြစ်ပြီဆိုရင် DB02 ကို start လုပ်ပါ။

DB02:

```bash
sudo systemctl start patroni
```

Log:

```bash
sudo journalctl -u patroni -f
```

ပြီးရင် DB03:

```bash
sudo systemctl start patroni
```

Cluster ကို DB node တစ်လုံးကနေ စစ်နိုင်ပါတယ်။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected:

```text
+ Cluster: coobs-postgresql ---------------------------------------------+
| Member      | Host       | Role    | State     | TL | Lag in MB |
+-------------+------------+---------+-----------+----+-----------+
| coobs-db-01 | 10.2.12.8  | Leader  | running   |  1 |           |
| coobs-db-02 | 10.2.12.9  | Replica | streaming |  1 |         0 |
| coobs-db-03 | 10.2.12.10 | Replica | streaming |  1 |         0 |
+-------------+------------+---------+-----------+----+-----------+
```

Replica နှစ်လုံးလုံး `streaming` ဖြစ်ရပါမယ်။

---

<a name="toc-section-13"></a>

## 13. PostgreSQL Replication Verification

Leader node ကိုဝင်ပါ။

```bash
sudo -u postgres psql
```

Replication status:

```sql
SELECT
    client_addr,
    application_name,
    state,
    sync_state,
    sent_lsn,
    write_lsn,
    flush_lsn,
    replay_lsn
FROM pg_stat_replication;
```

Expected အနေနဲ့ DB02 နဲ့ DB03 ရဲ့ IP address နှစ်ခုမြင်ရပါမယ်။

ဥပမာ -

```text
10.2.12.9
10.2.12.10
```

State:

```text
streaming
```

ဖြစ်ရပါမယ်။

psql ကနေထွက်ပါ။

```sql
\q
```

---

<a name="toc-section-14"></a>

## 14. Data Replication Test

Leader မှာ test database တစ်ခုဖန်တီးပါ။

```bash
sudo -u postgres psql
```

```sql
CREATE DATABASE patroni_test;
```

Database ကိုဝင်ပါ။

```sql
\c patroni_test
```

Table တည်ဆောက်ပါ။

```sql
CREATE TABLE replication_test (
    id SERIAL PRIMARY KEY,
    message TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);
```

Test data ထည့်ပါ။

```sql
INSERT INTO replication_test (message)
VALUES ('Patroni replication test');
```

စစ်ပါ။

```sql
SELECT * FROM replication_test;
```

Replica DB02 မှာ -

```bash
sudo -u postgres psql -d patroni_test
```

```sql
SELECT * FROM replication_test;
```

Replica DB03 မှာလည်း အတူတူစစ်ပါ။

```bash
sudo -u postgres psql -d patroni_test
```

```sql
SELECT * FROM replication_test;
```

Leader မှာထည့်ထားတဲ့ data ကို replicas နှစ်လုံးလုံးမှာ မြင်ရပါမယ်။

---

<a name="toc-section-15"></a>

## 15. Patroni REST API Verification

Patroni REST API က HAProxy health check အတွက် အသုံးပြုပါမယ်။

DB01:

```bash
curl -i http://10.2.12.8:8008/leader
```

DB02:

```bash
curl -i http://10.2.12.9:8008/leader
```

DB03:

```bash
curl -i http://10.2.12.10:8008/leader
```

Current Leader မှာ HTTP `200` ပြန်ရပါမယ်။

Replica nodes တွေမှာ `/leader` endpoint က HTTP `503` ပြန်နိုင်ပါတယ်။

Replica endpoint ကို စစ်နိုင်ပါတယ်။

```bash
curl -i http://10.2.12.8:8008/replica
curl -i http://10.2.12.9:8008/replica
curl -i http://10.2.12.10:8008/replica
```

Replica ဖြစ်နေတဲ့ node မှာ HTTP `200` ပြန်ရပါမယ်။

ဒီ endpoint တွေကို HAProxy က automatic leader detection အတွက် အသုံးပြုနိုင်ပါတယ်။

---

<a name="toc-section-16"></a>

## 16. Patroni Cluster Status Commands

Cluster status:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Cluster topology:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  topology
```

Cluster configuration:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  show-config
```

Member details:

```bash
curl -s http://127.0.0.1:8008/patroni | jq
```

---

<a name="toc-section-17"></a>

## 17. Planned Switchover Test

Switchover ဆိုတာ administrator က intentionally Leader ကို Replica တစ်လုံးဆီ ရွှေ့တာဖြစ်ပါတယ်။

Current cluster status:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Switchover:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  switchover
```

Patroni က -

```text
Current leader:
Candidate:
When should the switchover take place:
```

စသဖြင့် မေးပါမယ်။

ဥပမာ DB02 ကို Leader ပြောင်းချင်ရင် -

```text
Current leader: coobs-db-01
Candidate: coobs-db-02
When should the switchover take place: now
```

ပြီးရင် cluster ပြန်စစ်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

DB02 က Leader ဖြစ်ပြီး DB01 က Replica အဖြစ် ပြန် join ဖြစ်ရပါမယ်။

---

<a name="toc-section-18"></a>

## 18. Automatic Failover Test

Production failover test လုပ်မယ်ဆိုရင် maintenance window အတွင်းမှာပဲ လုပ်သင့်ပါတယ်။

Current Leader ကို အရင်ရှာပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

ဥပမာ `coobs-db-01` က Leader ဆိုရင် DB01 မှာ -

```bash
sudo systemctl stop patroni
```

အခြား DB node မှာ cluster ကိုကြည့်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Replica တစ်လုံးက Leader ဖြစ်လာရပါမယ်။

ဥပမာ -

```text
coobs-db-02   Leader
coobs-db-03   Replica
```

Old Leader ကို ပြန် start လုပ်ပါ။

```bash
sudo systemctl start patroni
```

Cluster ပြန်စစ်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Old Leader က Replica အဖြစ် ပြန် join ဖြစ်ရပါမယ်။

---

<a name="toc-section-19"></a>

## 19. Verify pg_rewind

Failover ဖြစ်သွားပြီး old Leader ကို restart လုပ်တဲ့အခါ Patroni က `pg_rewind` ကိုအသုံးပြုပြီး timeline အသစ်နဲ့ sync ပြန်လုပ်နိုင်ပါတယ်။

Log စစ်ပါ။

```bash
sudo journalctl -u patroni --since "10 minutes ago"
```

`pg_rewind` related log တွေရှာပါ။

```bash
sudo journalctl -u patroni | grep -i rewind
```

Cluster status ကိုပြန်စစ်ပါ။

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Old Leader က `Replica` + `streaming` ဖြစ်ရပါမယ်။

---

<a name="toc-section-20"></a>

## 20. HAProxy Integration

PostgreSQL client တွေက DB node ကို direct access မလုပ်ဘဲ HAProxy VIP ကနေ access လုပ်နိုင်အောင် HAProxy layer ထားနိုင်ပါတယ်။

Architecture:

```text
Application
    |
    v
Keepalived VIP
10.2.12.14
    |
    +----------------------+
    |                      |
coobs-db-lb-01        coobs-db-lb-02
10.2.12.6             10.2.12.7
    |
    v
HAProxy
    |
    +------------------------------+
    |              |               |
coobs-db-01    coobs-db-02     coobs-db-03
10.2.12.8      10.2.12.9       10.2.12.10
```

HAProxy က Patroni REST API ကို health check လုပ်ပြီး current Leader ဆီကို Read/Write traffic ပို့နိုင်ပါတယ်။

ဥပမာ HAProxy backend:

```haproxy
frontend postgresql_write
    bind *:5432
    mode tcp
    default_backend postgresql_primary

backend postgresql_primary
    mode tcp
    option httpchk GET /primary
    http-check expect status 200

    server coobs-db-01 10.2.12.8:5432 check port 8008
    server coobs-db-02 10.2.12.9:5432 check port 8008
    server coobs-db-03 10.2.12.10:5432 check port 8008
```

HAProxy configuration ကို production မှာအသုံးမပြုခင် Patroni version ရဲ့ REST API endpoint behavior ကို verify လုပ်သင့်ပါတယ်။

---

<a name="toc-section-21"></a>

## 21. PostgreSQL Connection Test Through HAProxy

HAProxy + Keepalived configuration ပြီးသွားရင် VIP ကနေ connection စမ်းပါ။

```bash
psql \
  -h 10.2.12.14 \
  -p 5432 \
  -U postgres \
  -d postgres
```

Current server ကိုကြည့်ပါ။

```sql
SELECT inet_server_addr();
```

Current PostgreSQL role ကိုကြည့်နိုင်ပါတယ်။

```sql
SELECT pg_is_in_recovery();
```

Leader:

```text
f
```

Replica:

```text
t
```

Read/Write endpoint ကနေ connect လုပ်ထားရင် `f` ဖြစ်ရပါမယ်။

---

<a name="toc-section-22"></a>

## 22. Firewall Ports

Required ports တွေကို firewall မှာ allow လုပ်ရပါမယ်။

| Port | Protocol | Source | Destination | Purpose |
|---|---|---|---|---|
| 5432 | TCP | HAProxy / Application | PostgreSQL | PostgreSQL |
| 8008 | TCP | HAProxy / Admin Network | PostgreSQL | Patroni REST API |
| 2379 | TCP | PostgreSQL Nodes | etcd Nodes | etcd Client |
| 2380 | TCP | etcd Nodes | etcd Nodes | etcd Peer |

Patroni REST API `8008` ကို Internet သို့မဟုတ် untrusted network ကနေ access မပေးသင့်ပါ။

PostgreSQL `5432` ကိုလည်း လိုအပ်တဲ့ application / HAProxy source တွေကပဲ access ရအောင် firewall restriction လုပ်သင့်ပါတယ်။

---

<a name="toc-section-23"></a>

## 23. Service Verification

Node တစ်လုံးချင်းစီမှာ -

```bash
sudo systemctl status patroni
```

```bash
sudo systemctl is-enabled patroni
```

Expected:

```text
enabled
```

Ports:

```bash
sudo ss -lntp | grep -E '5432|8008'
```

PostgreSQL process:

```bash
ps -ef | grep '[p]ostgres'
```

Patroni process:

```bash
ps -ef | grep '[p]atroni'
```

---

<a name="toc-section-24"></a>

## 24. Health Check Checklist

Deployment ပြီးသွားရင် အောက်က checklist ကို စစ်ပါ။

```text
[ ] DB01 hostname correct
[ ] DB02 hostname correct
[ ] DB03 hostname correct

[ ] NTP synchronized
[ ] Timezone correct
[ ] DNS/hosts resolution working

[ ] PostgreSQL 17 installed
[ ] Default 17/main cluster removed
[ ] Patroni installed
[ ] Patroni service enabled

[ ] etcd node 1 reachable
[ ] etcd node 2 reachable
[ ] etcd node 3 reachable

[ ] DB01 Leader
[ ] DB02 Replica streaming
[ ] DB03 Replica streaming

[ ] PostgreSQL replication test successful
[ ] Patroni REST API working
[ ] Planned switchover successful
[ ] Automatic failover successful
[ ] Old leader rejoined successfully

[ ] HAProxy health check working
[ ] Keepalived VIP working
[ ] Application can connect through VIP
```

---

<a name="toc-section-25"></a>

## 25. Useful Troubleshooting Commands

### Patroni logs

```bash
sudo journalctl -u patroni -n 100 --no-pager
```

Realtime:

```bash
sudo journalctl -u patroni -f
```

Errors only:

```bash
sudo journalctl -u patroni \
  --no-pager | grep -Ei "error|failed|fatal|exception"
```

### PostgreSQL cluster

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

### etcd connectivity

```bash
nc -zv 10.2.12.11 2379
nc -zv 10.2.12.12 2379
nc -zv 10.2.12.13 2379
```

### PostgreSQL port

```bash
nc -zv 10.2.12.8 5432
nc -zv 10.2.12.9 5432
nc -zv 10.2.12.10 5432
```

### Patroni API

```bash
curl http://10.2.12.8:8008/patroni
curl http://10.2.12.9:8008/patroni
curl http://10.2.12.10:8008/patroni
```

### PostgreSQL replication

```bash
sudo -u postgres psql -c \
"SELECT client_addr, application_name, state, sync_state FROM pg_stat_replication;"
```

### PostgreSQL recovery status

```bash
sudo -u postgres psql -c \
"SELECT pg_is_in_recovery();"
```

---

<a name="toc-section-26"></a>

## 26. Important Operational Rules

### Do not manually start PostgreSQL

Patroni-managed cluster မှာ -

```bash
sudo systemctl start postgresql
```

မလုပ်သင့်ပါ။

PostgreSQL process lifecycle ကို Patroni က control လုပ်ပါမယ်။

အသုံးပြုရမယ့် service က -

```bash
sudo systemctl start patroni
sudo systemctl stop patroni
sudo systemctl restart patroni
```

ဖြစ်ပါတယ်။

### Do not manually promote a replica

Production Patroni cluster မှာ -

```bash
pg_ctl promote
```

ကို manually မသုံးသင့်ပါ။

Switchover / failover ကို Patroni ကနေ လုပ်ပါ။

```bash
patronictl switchover
```

သို့မဟုတ်

```bash
patronictl failover
```

ကိုအသုံးပြုပါ။

### Do not modify dynamic Patroni settings only in YAML after bootstrap

`bootstrap.dcs` ထဲက configuration တွေဟာ cluster bootstrap ပြီးသွားတဲ့နောက် YAML ကို ပြောင်းရုံနဲ့ DCS configuration ပြောင်းသွားမှာမဟုတ်ပါ။

Running cluster configuration ကို ပြောင်းချင်ရင် -

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  edit-config
```

ကိုသုံးပါ။

Current configuration:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  show-config
```

---

<a name="toc-section-27"></a>

## 27. Security Recommendations

Production PostgreSQL cluster အတွက် အောက်ပါ security recommendations တွေကို လိုက်နာသင့်ပါတယ်။

1. Git repository ထဲမှာ production passwords မသိမ်းပါနဲ့။
2. Patroni config file ကို `600` permission သုံးပါ။
3. PostgreSQL authentication ကို `scram-sha-256` သုံးပါ။
4. PostgreSQL `5432` ကို trusted source တွေပဲ allow လုပ်ပါ။
5. Patroni REST API `8008` ကို internal management / HAProxy network ပဲ access ပေးပါ။
6. etcd port `2379/2380` ကို database / etcd infrastructure အတွင်းမှာပဲ allow လုပ်ပါ။
7. PostgreSQL superuser password ကို application မှာ မသုံးပါနဲ့။
8. Application တစ်ခုချင်းစီအတွက် database user သီးသန့်ဖန်တီးပါ။
9. Backup ကို HA/replication နဲ့ မတူညီတဲ့ system အနေနဲ့ သီးခြားထားပါ။
10. Password rotation policy ထားပါ။

---

<a name="toc-section-28"></a>

## 28. Backup Reminder

Patroni + streaming replication က High Availability အတွက်ဖြစ်ပြီး Backup အစားထိုးမဟုတ်ပါ။

ဥပမာ -

```text
Primary
   |
   +---- Replica
   |
   +---- Replica
```

ဆိုတာ hardware/node failure အတွက်ကောင်းပေမယ့် -

```text
DROP DATABASE
DELETE
bad application migration
data corruption
ransomware
```

လို logical problem တွေက replicas ဆီကိုပါ replicate ဖြစ်နိုင်ပါတယ်။

ဒါကြောင့် production cluster အတွက် separate backup system တစ်ခုထားသင့်ပါတယ်။

ဥပမာ -

```text
pgBackRest
```

သို့မဟုတ်

```text
Barman
```

တို့ကို နောက်ပိုင်းထည့်သွင်းနိုင်ပါတယ်။

---

<a name="toc-section-29"></a>

## 29. Final Cluster Architecture


<img src="../assets/guide-diagrams/postgresql-ha.svg" alt="PostgreSQL + Patroni HA — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://patroni.readthedocs.io/en/latest/)

```text
                     Application
                          |
                          v
                   10.2.12.14 VIP
                          |
              +-----------+-----------+
              |                       |
      coobs-db-lb-01            coobs-db-lb-02
        10.2.12.6                 10.2.12.7
              |                       |
              +---------HAProxy-------+
                          |
              +-----------+-----------+
              |           |           |
              v           v           v
         coobs-db-01  coobs-db-02  coobs-db-03
          10.2.12.8    10.2.12.9    10.2.12.10
            Leader       Replica       Replica
              |             |             |
              +-------------+-------------+
                            |
                        Patroni
                            |
              +-------------+-------------+
              |             |             |
              v             v             v
        coobs-etcd-01 coobs-etcd-02 coobs-etcd-03
         10.2.12.11    10.2.12.12    10.2.12.13
```

Components:

```text
PostgreSQL 17
    |
    +-- Patroni
          |
          +-- etcd 3-node DCS
          |
          +-- HAProxy
                |
                +-- Keepalived VIP
```

---

<a name="toc-section-30"></a>

## 30. Final Validation

Final verification:

```bash
sudo -u postgres /opt/patroni/venv/bin/patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected:

```text
Cluster: coobs-postgresql

coobs-db-01    Leader     running
coobs-db-02    Replica    streaming
coobs-db-03    Replica    streaming
```

Replication:

```bash
sudo -u postgres psql -c \
"SELECT client_addr, state, sync_state FROM pg_stat_replication;"
```

Expected:

```text
10.2.12.9    streaming
10.2.12.10   streaming
```

Etcd:

```bash
curl http://10.2.12.11:2379/health
curl http://10.2.12.12:2379/health
curl http://10.2.12.13:2379/health
```

Patroni API:

```bash
curl http://10.2.12.8:8008/patroni
curl http://10.2.12.9:8008/patroni
curl http://10.2.12.10:8008/patroni
```

အားလုံးမှန်ကန်ပါက PostgreSQL 17 + Patroni + etcd 3-node High Availability cluster installation ပြီးဆုံးပါပြီ။

---
*Best regards,*

> **Phyo Maung Maung**  
> *Sr. Solution Architect*  
> [East Wind Myanmar Co., Ltd.](https://eastwindmyanmar.com.mm)  
> `11/9/2026`
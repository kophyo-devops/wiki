# COOBS PostgreSQL 17 + Patroni 3-Node Installation & Configuration Guide

> Reusable deployment guide based on the working COOBS staging setup.
>
> **Target OS:** Ubuntu Server 26.04.1 LTS  
> **PostgreSQL tested version:** 17.11  
> **Architecture:** PostgreSQL 3 nodes + Patroni + external 3-node etcd DCS  
> **TLS/SSL:** Not included in this phase  
> **Replication:** Managed by Patroni

---

## 1. Architecture

| Hostname | IP Address | Initial Role |
|---|---:|---|
| coobs-db-01 | 10.2.12.8 | Initial Patroni Leader / PostgreSQL Primary |
| coobs-db-02 | 10.2.12.9 | Replica |
| coobs-db-03 | 10.2.12.10 | Replica |
| coobs-etcd-01 | 10.2.12.11 | etcd DCS |
| coobs-etcd-02 | 10.2.12.12 | etcd DCS |
| coobs-etcd-03 | 10.2.12.13 | etcd DCS |
| coobs-db-lb-01 | 10.2.12.6 | HAProxy later |
| coobs-db-lb-02 | 10.2.12.7 | HAProxy later |
| PostgreSQL VIP | 10.2.12.14/27 | Keepalived later |

Expected final state:

```text
coobs-db-01  10.2.12.8    Leader    running
coobs-db-02  10.2.12.9    Replica   streaming
coobs-db-03  10.2.12.10   Replica   streaming
```

---

## 2. Important Deployment Rules

For a fresh Patroni cluster:

- Install PostgreSQL binaries first.
- Do **not** create `17/main`.
- Do **not** run `initdb` manually.
- Do **not** run `pg_basebackup` manually.
- Do **not** manually create Primary/Standby replication before Patroni.
- Do **not** manually create `standby.signal`.
- Do **not** manually configure `primary_conninfo`.
- Disable the standalone PostgreSQL systemd service.
- Patroni controls the PostgreSQL lifecycle.
- etcd must be healthy before Patroni starts.
- Start DB01 first, confirm Leader, then start DB02, then DB03.

---

## 3. OS / Host Preparation

Perform on all three DB nodes.

### 3.1 Verify hostname and IP

```bash
hostname
hostnamectl
ip -br addr
```

Expected:

```text
coobs-db-01 = 10.2.12.8/27
coobs-db-02 = 10.2.12.9/27
coobs-db-03 = 10.2.12.10/27
```

If required:

```bash
sudo hostnamectl set-hostname coobs-db-01
```

Use the correct hostname for each node.

### 3.2 Timezone and NTP

```bash
sudo timedatectl set-timezone Asia/Yangon
timedatectl
chronyc sources -v
chronyc tracking
```

Expected:

```text
System clock synchronized: yes
NTP service: active
Leap status: Normal
```

If using internal NTP `10.2.10.24`:

```bash
sudo tee /etc/chrony/sources.d/internal-ntp.sources > /dev/null <<'EOF'
server 10.2.10.24 iburst prefer
EOF

sudo systemctl restart chrony
sudo chronyc makestep

chronyc sources -v
chronyc tracking
timedatectl
```

Preferred source should show:

```text
^* 10.2.10.24
```

### 3.3 Optional `/etc/hosts`

Only needed if internal DNS is unavailable.

```text
10.2.12.6   coobs-db-lb-01
10.2.12.7   coobs-db-lb-02

10.2.12.8   coobs-db-01
10.2.12.9   coobs-db-02
10.2.12.10  coobs-db-03

10.2.12.11  coobs-etcd-01
10.2.12.12  coobs-etcd-02
10.2.12.13  coobs-etcd-03
```

Verify:

```bash
getent hosts coobs-db-01
getent hosts coobs-db-02
getent hosts coobs-db-03
getent hosts coobs-etcd-01
getent hosts coobs-etcd-02
getent hosts coobs-etcd-03
```

---

## 4. Configure PGDG Repository

Perform on all DB nodes.

```bash
sudo rm -f /etc/apt/sources.list.d/pgdg.list
sudo rm -f /etc/apt/sources.list.d/pgdg.sources

sudo apt update
sudo apt install -y curl ca-certificates postgresql-common

sudo install -d /usr/share/postgresql-common/pgdg

sudo curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
  --fail \
  https://www.postgresql.org/media/keys/ACCC4CF8.asc

sudo tee /etc/apt/sources.list.d/pgdg.sources > /dev/null <<'EOF'
Types: deb
URIs: https://apt.postgresql.org/pub/repos/apt
Suites: resolute-pgdg
Architectures: amd64
Components: main
Signed-By: /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
EOF

sudo apt update
```

If `NO_PUBKEY 7FCC7D46ACCC4CF8` appears, the PGDG signing key was not installed correctly.

---

## 5. Prevent Automatic PostgreSQL Cluster Creation

Do this **before** installing `postgresql-17`.

```bash
sudo cp /etc/postgresql-common/createcluster.conf \
  /etc/postgresql-common/createcluster.conf.bak

sudo sed -i \
'/^[#[:space:]]*create_main_cluster[[:space:]]*=/d' \
/etc/postgresql-common/createcluster.conf

echo "create_main_cluster = false" | \
sudo tee -a /etc/postgresql-common/createcluster.conf

grep create_main_cluster /etc/postgresql-common/createcluster.conf
```

Expected:

```text
create_main_cluster = false
```

---

## 6. Install PostgreSQL 17

```bash
sudo apt install -y postgresql-17 postgresql-client-17

psql --version
/usr/lib/postgresql/17/bin/postgres --version
pg_lsclusters
```

Known working version:

```text
PostgreSQL 17.11
```

`pg_lsclusters` should show no cluster.

If a fresh empty `17/main` was accidentally created, remove it **only if you are certain it contains no data**:

```bash
sudo pg_dropcluster --stop 17 main
```

Never run that on a server containing real data.

---

## 7. Disable Standalone PostgreSQL Service

```bash
sudo systemctl disable --now postgresql.service

systemctl is-enabled postgresql.service
systemctl is-active postgresql.service
```

Expected:

```text
disabled
inactive
```

---

## 8. Install Patroni

```bash
sudo apt update
sudo apt install -y patroni python3-etcd python3-psycopg2

patroni --version
patronictl version
```

Do not start Patroni yet:

```bash
sudo systemctl disable --now patroni
```

---

## 9. Create Patroni Directories

```bash
sudo install -d \
  -o postgres \
  -g postgres \
  -m 700 \
  /var/lib/postgresql/17/patroni

sudo install -d \
  -o root \
  -g postgres \
  -m 750 \
  /etc/patroni
```

Verify PGDATA is empty:

```bash
sudo ls -la /var/lib/postgresql/17/patroni
```

Do **not** run `initdb`.

---

## 10. Password Planning

The following are **placeholder names only**:

```text
POSTGRES_SUPERUSER_PASSWORD
REPLICATION_PASSWORD
REWIND_PASSWORD
PATRONI_API_PASSWORD
```

Choose four strong passwords.

| Placeholder | Purpose |
|---|---|
| `POSTGRES_SUPERUSER_PASSWORD` | PostgreSQL `postgres` superuser |
| `REPLICATION_PASSWORD` | PostgreSQL `replicator` role |
| `REWIND_PASSWORD` | PostgreSQL `rewind_user` role |
| `PATRONI_API_PASSWORD` | Patroni REST API Basic Auth |

Use the same values on DB01, DB02 and DB03.

Do not manually create `replicator` or `rewind_user` on a fresh Patroni cluster.

---

## 11. Patroni Configuration

Create:

```bash
sudo nano /etc/patroni/config.yml
```

### 11.1 DB01 — `10.2.12.8`

```yaml
scope: coobs-postgresql
namespace: /service/
name: coobs-db-01

restapi:
  listen: 0.0.0.0:8008
  connect_address: 10.2.12.8:8008
  authentication:
    username: patroni_admin
    password: "CHANGE_ME_PATRONI_API_PASSWORD"

etcd3:
  hosts:
    - 10.2.12.11:2379
    - 10.2.12.12:2379
    - 10.2.12.13:2379

bootstrap:
  dcs:
    ttl: 30
    loop_wait: 10
    retry_timeout: 10
    maximum_lag_on_failover: 1048576

    postgresql:
      use_pg_rewind: true
      use_slots: true
      parameters:
        wal_level: replica
        hot_standby: "on"
        wal_log_hints: "on"
        max_wal_senders: 10
        max_replication_slots: 10
        password_encryption: scram-sha-256

  initdb:
    - encoding: UTF8
    - data-checksums

  pg_hba:
    - local all all peer
    - host all all 127.0.0.1/32 scram-sha-256

    - host replication replicator 10.2.12.8/32 scram-sha-256
    - host replication replicator 10.2.12.9/32 scram-sha-256
    - host replication replicator 10.2.12.10/32 scram-sha-256

    - host all rewind_user 10.2.12.8/32 scram-sha-256
    - host all rewind_user 10.2.12.9/32 scram-sha-256
    - host all rewind_user 10.2.12.10/32 scram-sha-256

    - host all all 10.2.12.6/32 scram-sha-256
    - host all all 10.2.12.7/32 scram-sha-256

postgresql:
  listen: 0.0.0.0:5432
  connect_address: 10.2.12.8:5432

  data_dir: /var/lib/postgresql/17/patroni
  bin_dir: /usr/lib/postgresql/17/bin
  pgpass: /var/lib/postgresql/.pgpass

  authentication:
    superuser:
      username: postgres
      password: "CHANGE_ME_POSTGRES_PASSWORD"

    replication:
      username: replicator
      password: "CHANGE_ME_REPLICATION_PASSWORD"

    rewind:
      username: rewind_user
      password: "CHANGE_ME_REWIND_PASSWORD"

  parameters:
    unix_socket_directories: '/var/run/postgresql'

tags:
  noloadbalance: false
  clonefrom: false
  nostream: false
```

### 11.2 DB02 — `10.2.12.9`

Use the DB01 configuration and change only:

```yaml
name: coobs-db-02
```

```yaml
restapi:
  connect_address: 10.2.12.9:8008
```

```yaml
postgresql:
  connect_address: 10.2.12.9:5432
```

### 11.3 DB03 — `10.2.12.10`

Use the DB01 configuration and change only:

```yaml
name: coobs-db-03
```

```yaml
restapi:
  connect_address: 10.2.12.10:8008
```

```yaml
postgresql:
  connect_address: 10.2.12.10:5432
```

Keep the same passwords and etcd endpoints on all nodes.

---

## 12. Secure Patroni Configuration

```bash
sudo chown root:postgres /etc/patroni
sudo chmod 750 /etc/patroni

sudo chown root:postgres /etc/patroni/config.yml
sudo chmod 640 /etc/patroni/config.yml
```

Verify:

```bash
sudo ls -ld /etc/patroni
sudo ls -l /etc/patroni/config.yml

sudo -u postgres test -r /etc/patroni/config.yml && \
echo "Patroni config readable: OK"
```

It is normal for the unprivileged `operations` user to receive `Permission denied` without `sudo`.

---

## 13. Verify etcd Before Patroni

```bash
nc -vz 10.2.12.11 2379
nc -vz 10.2.12.12 2379
nc -vz 10.2.12.13 2379
```

All three must succeed.

If etcd is not installed yet, `patroni --validate-config` may report the endpoints as unreachable. That is expected.

---

## 14. Validate Patroni Configuration

On all DB nodes:

```bash
sudo -u postgres patroni \
  --validate-config \
  /etc/patroni/config.yml
```

Successful validation normally produces no output.

---

## 15. Bootstrap DB01 First

Before starting:

```bash
sudo ls -la /var/lib/postgresql/17/patroni
sudo ss -lntp | grep -E ':5432|:8008'
```

PGDATA should be empty.

Start only DB01:

```bash
sudo systemctl enable --now patroni
```

Check:

```bash
sudo systemctl status patroni --no-pager
sudo journalctl -u patroni -n 100 --no-pager
```

Cluster status:

```bash
sudo -u postgres patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected:

```text
coobs-db-01  10.2.12.8  Leader  running
```

Verify:

```bash
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```

Expected:

```text
f
```

REST API:

```bash
curl -i http://10.2.12.8:8008/primary
```

Expected HTTP status: `200`.

---

## 16. Start DB02

After DB01 is healthy:

```bash
sudo systemctl enable --now patroni
sudo journalctl -u patroni -f
```

Verify:

```bash
sudo -u postgres patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected:

```text
coobs-db-01  10.2.12.8  Leader   running
coobs-db-02  10.2.12.9  Replica  streaming
```

---

## 17. Start DB03

After DB02 is streaming:

```bash
sudo systemctl enable --now patroni
```

Verify:

```bash
sudo -u postgres patronictl \
  -c /etc/patroni/config.yml \
  list
```

Expected final state:

```text
coobs-db-01  10.2.12.8   Leader   running
coobs-db-02  10.2.12.9   Replica  streaming
coobs-db-03  10.2.12.10  Replica  streaming
```

---

## 18. Verify Replication

On the current Leader:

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
    replay_lsn
FROM pg_stat_replication;
"
```

Expected replica state:

```text
coobs-db-02  10.2.12.9   streaming
coobs-db-03  10.2.12.10  streaming
```

---

## 19. Verify Recovery State

DB01:

```bash
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```

Expected: `f`

DB02 and DB03:

```bash
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```

Expected: `t`

---

## 20. Replication Functional Test

On Leader:

```bash
sudo -u postgres psql
```

```sql
CREATE DATABASE coobs_test;
\c coobs_test

CREATE TABLE replication_test (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    message text,
    created_at timestamptz DEFAULT now()
);

INSERT INTO replication_test(message)
VALUES ('COOBS Patroni replication test');

SELECT * FROM replication_test;
```

On DB02:

```bash
sudo -u postgres psql -d coobs_test -c \
"SELECT * FROM replication_test;"
```

On DB03:

```bash
sudo -u postgres psql -d coobs_test -c \
"SELECT * FROM replication_test;"
```

---

## 21. Required Ports

| Source | Destination | Port | Purpose |
|---|---|---:|---|
| DB01/02/03 | etcd01/02/03 | TCP 2379 | Patroni DCS |
| DB01/02/03 | DB01/02/03 | TCP 5432 | PostgreSQL streaming replication |
| DB-LB01/02 | DB01/02/03 | TCP 5432 | PostgreSQL backend traffic |
| DB-LB01/02 | DB01/02/03 | TCP 8008 | Patroni role health check |
| DB01/02/03 | DB01/02/03 | TCP 8008 | Patroni REST communication |

---

## 22. Useful Daily Commands

```bash
sudo -u postgres patronictl \
  -c /etc/patroni/config.yml \
  list
```

```bash
sudo systemctl status patroni --no-pager
```

```bash
sudo journalctl -u patroni -n 100 --no-pager
```

```bash
sudo journalctl -u patroni -f
```

```bash
sudo -u postgres psql -c "SELECT pg_is_in_recovery();"
```

---

## 23. Common Problems

### PGDG `NO_PUBKEY 7FCC7D46ACCC4CF8`

Reinstall the PGDG signing key and use the `Signed-By` `.sources` repository.

### `pg_lsclusters` shows `17 main`

For a completely fresh empty server only:

```bash
sudo pg_dropcluster --stop 17 main
```

### Patroni says etcd endpoints are unreachable

Check:

```bash
nc -vz 10.2.12.11 2379
nc -vz 10.2.12.12 2379
nc -vz 10.2.12.13 2379
```

### `/etc/patroni/config.yml: Permission denied`

Use `sudo`. Correct permissions are:

```text
/etc/patroni             root:postgres 750
/etc/patroni/config.yml  root:postgres 640
```

---

## 24. Do Not Do These

Do not manually manage a healthy Patroni cluster with:

```bash
sudo systemctl restart postgresql
pg_ctlcluster ...
```

Do not manually build replication before Patroni on a fresh cluster.

---

## 25. Fast Deployment Checklist

```text
[ ] Hostname/IP correct
[ ] Chrony synchronized
[ ] PGDG repository configured
[ ] create_main_cluster = false
[ ] PostgreSQL 17 installed
[ ] pg_lsclusters empty
[ ] postgresql.service disabled
[ ] Patroni installed
[ ] Patroni PGDATA empty
[ ] /etc/patroni/config.yml created
[ ] Same credentials on DB01/DB02/DB03
[ ] etcd .11/.12/.13 reachable on TCP 2379
[ ] Patroni validation passes
[ ] Start DB01 first
[ ] DB01 = Leader
[ ] Start DB02
[ ] DB02 = streaming Replica
[ ] Start DB03
[ ] DB03 = streaming Replica
[ ] Replication test passes
```

---

## 26. Verified COOBS Working Result

```text
+-------------+------------+---------+-----------+
| Member      | Host       | Role    | State     |
+-------------+------------+---------+-----------+
| coobs-db-01 | 10.2.12.8  | Leader  | running   |
| coobs-db-02 | 10.2.12.9  | Replica | streaming |
| coobs-db-03 | 10.2.12.10 | Replica | streaming |
+-------------+------------+---------+-----------+
```

Next layer:

```text
Application
    |
    v
10.2.12.14 PostgreSQL VIP
    |
    v
HAProxy / Keepalived
    |
    v
Current Patroni Leader
```

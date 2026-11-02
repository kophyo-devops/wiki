# COOBS etcd 3-Node Installation & Configuration Guide

> Reusable deployment guide based on the working COOBS staging etcd cluster.
>
> **Target OS:** Ubuntu Server 26.04.1 LTS  
> **etcd tested version:** 3.7.3  
> **Cluster size:** 3 voting members  
> **Quorum:** 2 of 3  
> **TLS/mTLS:** Not included in this phase  
> **Network:** Internal/private network

---

## 1. Architecture

| Hostname | IP Address | Physical Host | Role |
|---|---:|---:|---|
| coobs-etcd-01 | 10.2.12.11 | 10.2.11.27 | etcd member |
| coobs-etcd-02 | 10.2.12.12 | 10.2.11.28 | etcd member |
| coobs-etcd-03 | 10.2.12.13 | 10.2.11.29 | etcd member |

Patroni clients:

```text
coobs-db-01 = 10.2.12.8
coobs-db-02 = 10.2.12.9
coobs-db-03 = 10.2.12.10
```

etcd ports:

| Port | Protocol | Purpose |
|---:|---|---|
| 2379 | TCP | Client/API traffic; Patroni connects here |
| 2380 | TCP | etcd peer/Raft traffic |

Do not expose TCP 2379 or TCP 2380 to the public Internet.

---

## 2. Important Design Rules

- Use 3 members, not 2.
- Place the 3 etcd VMs on separate physical hosts/failure domains when possible.
- All 3 nodes must use the same `initial-cluster`.
- Each node has a unique `name` and local IP.
- `initial-cluster-state: new` is used for the initial bootstrap.
- `initial-cluster-token` must match on all nodes.
- Runtime Internet access is not required.
- Internet access is only needed if downloading packages/binaries directly from public repositories.
- `network-online.target` means the local network is ready; it does **not** mean Internet access is available.
- Patroni uses TCP 2379.
- etcd members use TCP 2380 for Raft peer communication.

---

## 3. OS / Host Preparation

Perform on all 3 etcd nodes.

### 3.1 Verify hostname and IP

```bash
hostname
hostnamectl
ip -br addr
```

Expected:

```text
coobs-etcd-01 = 10.2.12.11/27
coobs-etcd-02 = 10.2.12.12/27
coobs-etcd-03 = 10.2.12.13/27
```

Set if needed:

```bash
sudo hostnamectl set-hostname coobs-etcd-01
```

Use the correct hostname on each VM.

---

## 4. Time Synchronization

Set timezone:

```bash
sudo timedatectl set-timezone Asia/Yangon
```

Check:

```bash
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

If Ubuntu public NTS pools appear as `^?` and the environment intentionally blocks NTS/Internet access, disable the default public NTS source file and use the internal NTP source only.

---

## 5. Optional `/etc/hosts`

Use only if internal DNS does not resolve the names.

```text
10.2.12.8    coobs-db-01
10.2.12.9    coobs-db-02
10.2.12.10   coobs-db-03

10.2.12.11   coobs-etcd-01
10.2.12.12   coobs-etcd-02
10.2.12.13   coobs-etcd-03
```

Verify:

```bash
getent hosts coobs-etcd-01
getent hosts coobs-etcd-02
getent hosts coobs-etcd-03
```

---

## 6. Verify Internal Connectivity

From each etcd node:

```bash
ping -c 2 10.2.12.11
ping -c 2 10.2.12.12
ping -c 2 10.2.12.13
```

---

## 7. Install etcd Official Binary

The tested deployment used:

```text
etcd v3.7.3
```

For future deployments, verify whether a newer approved version should be used.

Install prerequisites:

```bash
sudo apt update
sudo apt install -y curl tar
```

Check architecture:

```bash
dpkg --print-architecture
```

Expected:

```text
amd64
```

Set the version variable:

```bash
export ETCD_VER=v3.7.3
```

Verify it before using it:

```bash
echo "$ETCD_VER"
```

Expected:

```text
v3.7.3
```

### Important: avoid the empty `ETCD_VER` error

If `ETCD_VER` is empty, this:

```bash
tar -xzf etcd-${ETCD_VER}-linux-amd64.tar.gz
```

expands to:

```text
etcd--linux-amd64.tar.gz
```

and fails with:

```text
Cannot open: No such file or directory
```

Always run:

```bash
export ETCD_VER=v3.7.3
echo "$ETCD_VER"
```

before the download/extract commands.

Download:

```bash
cd /tmp

curl -L \
"https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-amd64.tar.gz" \
-o "etcd-${ETCD_VER}-linux-amd64.tar.gz"
```

Verify the file:

```bash
ls -lh /tmp/etcd-${ETCD_VER}-linux-amd64.tar.gz
```

Extract:

```bash
tar -xzf etcd-${ETCD_VER}-linux-amd64.tar.gz
```

Inspect:

```bash
ls -l etcd-${ETCD_VER}-linux-amd64/
```

Expected binaries:

```text
etcd
etcdctl
etcdutl
```

Install:

```bash
sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcd \
  /usr/local/bin/etcd

sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcdctl \
  /usr/local/bin/etcdctl

sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcdutl \
  /usr/local/bin/etcdutl
```

Verify:

```bash
etcd --version
etcdctl version
etcdutl version
```

---

## 8. Create Dedicated etcd User

On all 3 etcd nodes:

```bash
sudo useradd \
  --system \
  --home /var/lib/etcd \
  --shell /usr/sbin/nologin \
  etcd
```

Verify:

```bash
getent passwd etcd
```

Example working output:

```text
etcd:x:999:983::/var/lib/etcd:/usr/sbin/nologin
```

`/usr/sbin/nologin` is correct because this account is for the service, not interactive login.

---

## 9. Create Directories

Data directory:

```bash
sudo install -d \
  -o etcd \
  -g etcd \
  -m 700 \
  /var/lib/etcd
```

Configuration directory:

```bash
sudo install -d \
  -o root \
  -g etcd \
  -m 750 \
  /etc/etcd
```

Verify:

```bash
ls -ld /var/lib/etcd
ls -ld /etc/etcd
```

Expected:

```text
drwx------ etcd etcd /var/lib/etcd
drwxr-x--- root etcd /etc/etcd
```

---

## 10. etcd Node Configuration

Create:

```bash
sudo nano /etc/etcd/etcd.yml
```

### 10.1 coobs-etcd-01 — `10.2.12.11`

```yaml
name: coobs-etcd-01

data-dir: /var/lib/etcd

listen-client-urls: http://127.0.0.1:2379,http://10.2.12.11:2379
advertise-client-urls: http://10.2.12.11:2379

listen-peer-urls: http://10.2.12.11:2380
initial-advertise-peer-urls: http://10.2.12.11:2380

initial-cluster: "coobs-etcd-01=http://10.2.12.11:2380,coobs-etcd-02=http://10.2.12.12:2380,coobs-etcd-03=http://10.2.12.13:2380"

initial-cluster-state: new
initial-cluster-token: coobs-postgresql-etcd-cluster

strict-reconfig-check: true

logger: zap
log-level: info
log-outputs:
  - stderr
```

### 10.2 coobs-etcd-02 — `10.2.12.12`

```yaml
name: coobs-etcd-02

data-dir: /var/lib/etcd

listen-client-urls: http://127.0.0.1:2379,http://10.2.12.12:2379
advertise-client-urls: http://10.2.12.12:2379

listen-peer-urls: http://10.2.12.12:2380
initial-advertise-peer-urls: http://10.2.12.12:2380

initial-cluster: "coobs-etcd-01=http://10.2.12.11:2380,coobs-etcd-02=http://10.2.12.12:2380,coobs-etcd-03=http://10.2.12.13:2380"

initial-cluster-state: new
initial-cluster-token: coobs-postgresql-etcd-cluster

strict-reconfig-check: true

logger: zap
log-level: info
log-outputs:
  - stderr
```

### 10.3 coobs-etcd-03 — `10.2.12.13`

```yaml
name: coobs-etcd-03

data-dir: /var/lib/etcd

listen-client-urls: http://127.0.0.1:2379,http://10.2.12.13:2379
advertise-client-urls: http://10.2.12.13:2379

listen-peer-urls: http://10.2.12.13:2380
initial-advertise-peer-urls: http://10.2.12.13:2380

initial-cluster: "coobs-etcd-01=http://10.2.12.11:2380,coobs-etcd-02=http://10.2.12.12:2380,coobs-etcd-03=http://10.2.12.13:2380"

initial-cluster-state: new
initial-cluster-token: coobs-postgresql-etcd-cluster

strict-reconfig-check: true

logger: zap
log-level: info
log-outputs:
  - stderr
```

---

## 11. Configuration Rules

These values must be identical on all 3 nodes:

```text
initial-cluster
initial-cluster-state
initial-cluster-token
```

These values are node-specific:

```text
name
listen-client-urls
advertise-client-urls
listen-peer-urls
initial-advertise-peer-urls
```

---

## 12. Secure Configuration File

```bash
sudo chown root:etcd /etc/etcd/etcd.yml
sudo chmod 640 /etc/etcd/etcd.yml
```

Verify:

```bash
sudo ls -l /etc/etcd/etcd.yml

sudo -u etcd test -r /etc/etcd/etcd.yml && \
echo "etcd config readable: OK"
```

Expected:

```text
-rw-r----- root etcd /etc/etcd/etcd.yml
etcd config readable: OK
```

---

## 13. Create systemd Service

Create:

```bash
sudo nano /etc/systemd/system/etcd.service
```

Use:

```ini
[Unit]
Description=etcd distributed key-value store
After=network-online.target
Wants=network-online.target

[Service]
Type=notify
User=etcd
Group=etcd

ExecStart=/usr/local/bin/etcd --config-file=/etc/etcd/etcd.yml

Restart=on-failure
RestartSec=5
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target
```

### `network-online.target` does not mean Internet

These lines:

```ini
After=network-online.target
Wants=network-online.target
```

mean:

```text
local network interface ready
IP configuration ready
then start etcd
```

They do **not** require Internet access.

A line such as:

```ini
Documentation=https://etcd.io/docs/
```

is optional metadata only. It does not cause the service to access the Internet.

Reload systemd:

```bash
sudo systemctl daemon-reload
```

---

## 14. Firewall Rules

Check:

```bash
sudo ufw status
```

If UFW is active, allow Patroni nodes to TCP 2379:

```bash
sudo ufw allow from 10.2.12.8 to any port 2379 proto tcp
sudo ufw allow from 10.2.12.9 to any port 2379 proto tcp
sudo ufw allow from 10.2.12.10 to any port 2379 proto tcp
```

Allow etcd members to TCP 2379 if needed for administration:

```bash
sudo ufw allow from 10.2.12.11 to any port 2379 proto tcp
sudo ufw allow from 10.2.12.12 to any port 2379 proto tcp
sudo ufw allow from 10.2.12.13 to any port 2379 proto tcp
```

Allow Raft peer traffic:

```bash
sudo ufw allow from 10.2.12.11 to any port 2380 proto tcp
sudo ufw allow from 10.2.12.12 to any port 2380 proto tcp
sudo ufw allow from 10.2.12.13 to any port 2380 proto tcp
```

Never expose 2379/2380 to the Internet.

---

## 15. Check Ports Before Starting

```bash
sudo ss -lntp | grep -E ':2379|:2380'
```

Before etcd starts, no process should already be listening on these ports.

---

## 16. Enable and Start etcd

Enable on all 3 nodes:

```bash
sudo systemctl enable etcd
```

Start each node:

```bash
sudo systemctl start etcd
```

It is normal for the first member to log temporary quorum/election warnings until at least 2 members are online.

---

## 17. Service Verification

```bash
sudo systemctl status etcd --no-pager
```

Expected:

```text
Active: active (running)
```

Ports:

```bash
sudo ss -lntp | grep -E ':2379|:2380'
```

Example ETCD01:

```text
127.0.0.1:2379
10.2.12.11:2379
10.2.12.11:2380
```

Logs:

```bash
sudo journalctl -u etcd -n 100 --no-pager
```

Live logs:

```bash
sudo journalctl -u etcd -f
```

---

## 18. Verify Cluster Health

From any etcd node:

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379,http://10.2.12.12:2379,http://10.2.12.13:2379 \
  endpoint health
```

Expected:

```text
http://10.2.12.11:2379 is healthy
http://10.2.12.12:2379 is healthy
http://10.2.12.13:2379 is healthy
```

A result containing:

```text
successfully committed proposal
```

confirms that the endpoint can participate in a successful Raft write.

---

## 19. Verify Endpoint Status

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379,http://10.2.12.12:2379,http://10.2.12.13:2379 \
  endpoint status \
  --write-out=table
```

Verified working COOBS state:

```text
VERSION       = 3.7.3
IS LEARNER    = false on all 3
RAFT TERM     = same on all 3
RAFT INDEX    = same / nearly same
ERRORS        = none
```

Exactly one member shows:

```text
IS LEADER = true
```

That is the **etcd/Raft leader**, not the PostgreSQL Primary.

---

## 20. Verify Member List

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379 \
  member list \
  --write-out=table
```

Expected members:

```text
coobs-etcd-01  started
coobs-etcd-02  started
coobs-etcd-03  started
```

All should have:

```text
IS LEARNER = false
```

---

## 21. Write / Read Replication Test

Write through ETCD01:

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379 \
  put coobs-test "etcd-cluster-ok"
```

Expected:

```text
OK
```

Read through ETCD03:

```bash
etcdctl \
  --endpoints=http://10.2.12.13:2379 \
  get coobs-test
```

Expected:

```text
coobs-test
etcd-cluster-ok
```

Delete:

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379 \
  del coobs-test
```

A result of:

```text
1
```

means one key was deleted.

Verify the test key is gone:

```bash
etcdctl \
  --endpoints=http://10.2.12.11:2379,http://10.2.12.12:2379,http://10.2.12.13:2379 \
  get coobs-test
```

No output means the test key is gone.

---

## 22. Verify from PostgreSQL / Patroni Nodes

On DB01, DB02 and DB03:

```bash
nc -vz 10.2.12.11 2379
nc -vz 10.2.12.12 2379
nc -vz 10.2.12.13 2379
```

Expected:

```text
Connection ... succeeded!
```

Then validate Patroni:

```bash
sudo -u postgres patroni \
  --validate-config \
  /etc/patroni/config.yml
```

Successful validation normally produces no output.

---

## 23. Verified COOBS Working Result

```text
coobs-etcd-01  10.2.12.11  started
coobs-etcd-02  10.2.12.12  started
coobs-etcd-03  10.2.12.13  started
```

All endpoints:

```text
healthy
```

Raft state:

```text
3 voting members
Quorum = 2
1 current Raft leader
2 followers
```

---

## 24. Internet Access Requirements

Runtime etcd does not require Internet access.

Required internal traffic:

```text
Patroni DB nodes -> etcd nodes
TCP 2379

etcd node <-> etcd node
TCP 2380

Internal NTP
UDP 123

Internal DNS
UDP/TCP 53
```

Internet may be required only during:

```text
apt update / apt install
curl download from GitHub
future updates
```

For hardened environments, use controlled egress, a proxy or internal mirrors.

---

## 25. Common Problems

### Error: `etcd--linux-amd64.tar.gz: Cannot open`

Cause: `ETCD_VER` is empty.

Fix:

```bash
export ETCD_VER=v3.7.3
echo "$ETCD_VER"
```

Then download/extract again.

### Chrony says `System clock synchronized: no`

Check:

```bash
chronyc sources -v
chronyc tracking
```

For internal NTP, prefer:

```text
^* 10.2.10.24
```

Then:

```bash
sudo chronyc makestep
```

Expected:

```text
System clock synchronized: yes
Leap status: Normal
```

### etcd service uses `network-online.target`

Keep:

```ini
After=network-online.target
Wants=network-online.target
```

This only waits for the local network/IP to be ready; it does not require Internet connectivity.

### Member cannot join cluster

Check peer connectivity:

```bash
nc -vz 10.2.12.11 2380
nc -vz 10.2.12.12 2380
nc -vz 10.2.12.13 2380
```

Compare `initial-cluster` on all 3 nodes.

---

## 26. Fast Deployment Checklist

```text
[ ] Hostnames correct
[ ] IP addresses correct
[ ] Chrony synchronized
[ ] ETCD_VER exported and verified
[ ] etcd binary installed
[ ] etcdctl installed
[ ] etcdutl installed
[ ] etcd system user created
[ ] /var/lib/etcd owner etcd:etcd mode 700
[ ] /etc/etcd owner root:etcd mode 750
[ ] /etc/etcd/etcd.yml owner root:etcd mode 640
[ ] Same initial-cluster on all 3 nodes
[ ] Same initial-cluster-token on all 3 nodes
[ ] Correct node-specific IPs
[ ] TCP 2379 permitted
[ ] TCP 2380 permitted between peers
[ ] systemd unit created
[ ] etcd enabled and running
[ ] endpoint health = healthy on all 3
[ ] member list = 3 started members
[ ] one Raft leader
[ ] all members IS LEARNER = false
[ ] write/read test passes
[ ] DB nodes can reach all 3 endpoints on TCP 2379
[ ] Patroni config validation passes
```

---

## 27. Final Topology

```text
                  etcd / Patroni DCS

                 coobs-etcd-01
                   10.2.12.11
                       |
                       | TCP 2380 Raft
                +------+------+
                |             |
                v             v
          coobs-etcd-02   coobs-etcd-03
            10.2.12.12      10.2.12.13

                  Quorum = 2 / 3


Patroni clients:

coobs-db-01 .8  ----\
coobs-db-02 .9  -----+---- TCP 2379 ----> etcd cluster
coobs-db-03 .10 ----/
```

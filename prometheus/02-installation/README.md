# Phase 02 — Installation နှင့် Configuration

[မာတိကာသို့](../README.md)

<img src="../assets/lab-topology.svg" alt="lab topology" width="960" />

<img src="../assets/targets-ui.svg" alt="targets ui" width="960" />

## 1. Lab အတွက် VM ပြင်ဆင်ခြင်း

Ubuntu 24.04 LTS amd64 ကို အခြေခံထားပါတယ်။ Ubuntu 26.04 LTS သုံးရင် Package နဲ့ Software Compatibility ကို အရင်စစ်ပါ။

| VM | နမူနာ IP | vCPU | RAM |
| --- | --- | ---: | ---: |
| MON | 192.0.2.10 | 4 | 8 GiB |
| APP | 192.0.2.20 | 2 | 4 GiB |
| DB | 192.0.2.30 | 2 | 4 GiB |

MON အတွက် Disk 60 GiB ခန့် စတင်သတ်မှတ်နိုင်ပါတယ်။ ဒီ IP တွေကို ကိုယ့် Lab IP နဲ့ အစားထိုးပါ။ NTP၊ DNS၊ SSH နဲ့ Firewall ကို အရင်စစ်ထားပါ။

## 2. Official Binary နဲ့ Install လုပ်ခြင်း

APT Repository အသစ်မထည့်ဘဲ Binary ကို တိုက်ရိုက်ချတဲ့နည်းပါ။ Version အဟောင်းနဲ့ အသစ်ကို သီးခြားသိမ်းပြီး Symlink ပြောင်းနိုင်လို့ Upgrade လုပ်ရတာ အဆင်ပြေပါတယ်။

[Official Download](https://prometheus.io/download/) မှာ သုံးမယ့် Version ရွေးပါ။ ဒီ Folder ထဲက prometheus.yml နဲ့ prometheus.service ကို /tmp ထဲ အရင်ကူးထားပါ။ အောက်ပါ Command တွေကို MON မှာ Run ပါ။

```bash
sudo apt update
sudo apt install -y curl wget ca-certificates tar
uname -m
read -rp 'Version (without v): ' V
cd /tmp
wget "https://github.com/prometheus/prometheus/releases/download/v${V}/prometheus-${V}.linux-amd64.tar.gz"
sha256sum "prometheus-${V}.linux-amd64.tar.gz"
```

Official Checksum နဲ့ တိုက်စစ်ပြီး ကိုက်ညီမှ ဆက်လုပ်ပါ။ amd64 မဟုတ်ရင် Architecture အလိုက် Archive ပြောင်းယူရပါမယ်။

```bash
tar xzf "prometheus-${V}.linux-amd64.tar.gz"
sudo useradd --system --no-create-home --shell /usr/sbin/nologin prometheus
sudo install -d /opt/prometheus /etc/prometheus/rules
sudo install -d -o prometheus -g prometheus /var/lib/prometheus
sudo cp -a "prometheus-${V}.linux-amd64" /opt/prometheus/
sudo ln -sfn "/opt/prometheus/prometheus-${V}.linux-amd64" /opt/prometheus/current
sudo install -m 0640 -o root -g prometheus prometheus.yml /etc/prometheus/prometheus.yml
sudo install -m 0644 prometheus.service /etc/systemd/system/prometheus.service
sudo -u prometheus /opt/prometheus/current/promtool check config /etc/prometheus/prometheus.yml
sudo systemctl daemon-reload
sudo systemctl enable --now prometheus
curl -fsS http://127.0.0.1:9090/-/ready
```

Service Account ရှိပြီးသားဆို useradd ကို ထပ်မလုပ်ပါနဲ့။ Service က 127.0.0.1:9090 မှာပဲ Listen လုပ်ထားပါတယ်။ ကိုယ့်စက်ကနေ ကြည့်ချင်ရင် SSH Tunnel သုံးပါ။

```bash
ssh -L 9090:127.0.0.1:9090 user@MON_IP
```

Browser မှာ http://localhost:9090 ဖွင့်ပြီး up လို့ Query ရေးကြည့်ပါ။ 

## 3. Docker Compose နဲ့ Install လုပ်ခြင်း

Native Installation အစား Docker သုံးချင်ရင် [compose.yaml](./compose.yaml) ကို သုံးနိုင်ပါတယ်။ .env ဖိုင်မှာ PROMETHEUS_VERSION နဲ့ GRAFANA_VERSION ကို Official Image Tag အတိုင်း သတ်မှတ်ပါ။

```bash
docker compose config
docker compose pull
docker compose up -d
docker compose ps
docker compose logs -f prometheus
```

Native နဲ့ Compose ကို Port တူတူနဲ့ တစ်ပြိုင်နက် မဖွင့်ပါနဲ့။ Grafana က Prometheus ကို http://prometheus:9090 နဲ့ ခေါ်ရပါမယ်။ Container ထဲက localhost ဟာ အဲဒီ Container ကိုယ်တိုင်ကိုသာ ဆိုလိုတာပါ။ Data ဖျက်ဖို့ ရည်ရွယ်ချက်မရှိရင် docker compose down -v မသုံးပါနဲ့။

## 4. Upgrade နဲ့ Rollback

Configuration နဲ့ TSDB Snapshot ကို အရင် Backup ယူပါ။ Release Notes မှာ Storage Format Compatibility စစ်ပြီး Binary အသစ်ကို Folder သီးသန့်နဲ့ ထည့်ပါ။ promtool အသစ်နဲ့ Configuration စစ်ပြီးမှ Symlink ပြောင်း၊ Service Restart လုပ်ပါ။ Readiness၊ Target Status နဲ့ Query ကို စစ်ပါ။

Rollback လုပ်ရင် Storage Format ကိုက်ညီမှ Binary အဟောင်းကို ပြန်သုံးပါ။ မကိုက်ညီရင် စမ်းသပ်ပြီးသား Backup ကနေ Restore လုပ်ပါ။ ပြဿနာတက်တိုင်း WAL ကို အရင်ဖျက်တာမျိုး မလုပ်သင့်ပါဘူး။

## 5. ပြဿနာစစ်ဆေးရန်

```bash
sudo systemctl status prometheus
sudo journalctl -u prometheus -n 100
sudo ss -lntp
df -h
curl -fsS http://127.0.0.1:9090/-/healthy
curl -fsS http://127.0.0.1:9090/-/ready
```

Permission Error ဆို Service Account နဲ့ Directory Permission ကို စစ်ပါ။ Port Bind မရရင် Port တူနေသလား ကြည့်ပါ။ Target Down ဆို /targets ထဲက Error ကို ဖတ်ပြီး Prometheus ရှိတဲ့ Network Namespace ကနေ Endpoint ကို ခေါ်စမ်းပါ။

## 6. Checksum ကို Command နဲ့ စစ်ခြင်း

Download Page မှာ ပြထားတဲ့ SHA256 တန်ဖိုးကို ကူးပြီး အောက်ပါအတိုင်း စစ်နိုင်ပါတယ်။ Archive နာမည်နဲ့ Version ကို မပြောင်းမိဖို့ သတိထားပါ။
```bash
cd /tmp
read -rp 'Official SHA256: ' EXPECTED
printf '%s  %s\n' "$EXPECTED" "prometheus-$V.linux-amd64.tar.gz" | sha256sum -c -
# OK ဖြစ်မှ Extract လုပ်ပါ။
```

Config File တည်နေရာနဲ့ Permission မှန်မမှန် အောက်ပါအတိုင်း စစ်ပါ။
```bash
sudo -u prometheus /opt/prometheus/current/promtool check config /etc/prometheus/prometheus.yml
sudo systemctl reload prometheus
sudo journalctl -u prometheus --since '5 minutes ago' --no-pager
curl -fsS http://127.0.0.1:9090/api/v1/status/config
```

## 7. Docker Compose ကို အစကနေ စမ်းခြင်း

Docker Engine ရှိပြီးသား VM မှာ ဒီ Folder ကို Terminal နဲ့ ဖွင့်ပါ။
```bash
docker version
docker compose version
read -rp 'Prometheus image tag (include v if required): ' P
read -rp 'Grafana image tag: ' G
printf 'PROMETHEUS_VERSION=%s\nGRAFANA_VERSION=%s\n' "$P" "$G" > .env
docker compose config
docker compose pull
docker compose up -d
curl -fsS http://127.0.0.1:9090/-/ready
docker compose exec prometheus promtool check config /etc/prometheus/prometheus.yml
```

Compose မှာ Alert Rules ထပ်ထည့်ရင် prometheus.yml ရဲ့ rule_files နဲ့ Volume Mount ကိုပါ ထည့်ရပါမယ်။ Grafana Data Source အတွက် Service Name သုံးပါ။ Host ပေါ်က Port ကို SSH Tunnel နဲ့ ဖွင့်ကြည့်နိုင်ပါတယ်။

## 8. ရလဒ်စစ်ဆေးရန်

| စစ်ရမည့်အရာ | အောင်မြင်လျှင် |
| --- | --- |
| /-/healthy | HTTP 200 |
| /-/ready | HTTP 200 |
| Query up{job="prometheus"} | 1 |
| systemctl is-active prometheus | active |
| Restart ပြီး History | Data Directory/Volume မဖျက်ထားရင် ကျန်နေမည် |

Service ရပ်ဖို့ systemctl stop prometheus သုံးနိုင်ပါတယ်။ Config ပြင်ပြီး Reload မအောင်မြင်ရင် Log ထဲက Error ကို ဖတ်၊ Backup Config ပြန်ထားပြီး Reload လုပ်ပါ။

ကိုးကားရန်: https://prometheus.io/docs/prometheus/latest/configuration/configuration/


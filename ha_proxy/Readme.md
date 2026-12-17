![HAProxy representative icon](../assets/project-icons/network.svg)

# HAProxy — Installation, Configuration & Operations

HAProxy (High Availability Proxy) က Client တွေရဲ့ TCP connection နဲ့ HTTP request တွေကို backend server များဆီ ဖြန့်ဝေပေးနိုင်တဲ့ open-source Load Balancer ဖြစ်ပါတယ်။ Health check ဖြင့် backend အလုပ်လုပ်နေသလား စစ်နိုင်ပြီး ပျက်နေတဲ့ backend ဆီ connection အသစ် မပို့တော့အောင် ထိန်းနိုင်ပါတယ်။ HAProxy တစ်စက်တည်းရှိရင်တော့ Load Balancer ကိုယ်တိုင် single point of failure ဖြစ်နေဆဲပါ။

Ubuntu 24.04 LTS VM ပေါ်မှာ HAProxy Community Edition ကို APT နဲ့ တင်မယ့် နမူနာဖြစ်ပါတယ်။ Lab ကနေ UAT၊ Production နဲ့ Operation Handover အထိ ဆက်သုံးနိုင်ဖို့ ပြုစုထားပါတယ်။ Command တွေကို လက်တွေ့ VM မှာ စမ်းသပ်ပြီး အတည်ပြုထားတာ မဟုတ်သေးပါ။

<a name="toc"></a>

## မာတိကာ (Table of Contents)

- [01 — Architecture & concepts](#architecture)
- [02 — Installation](#installation)
- [03 — HTTP load balancing](#http)
- [04 — TCP load balancing](#tcp)
- [05 — TLS termination](#tls)
- [06 — Statistics dashboard](#stats)
- [07 — PostgreSQL / Patroni](#patroni)
- [08 — Lab & UAT](#uat)
- [09 — Production & rollback](#production)
- [10 — Troubleshooting](#troubleshooting)
- [11 — Operation handover](#handover)
- [References](#references)

<a name="architecture"></a>

## 01 — Architecture & concepts

<img src="./assets/architecture.svg" alt="HAProxy HTTP load balancer and backend health checks" width="960" />

*Lab နမူနာ topology ဖြစ်ပြီး actual deployment မဟုတ်ပါ။*

| အပိုင်း | ရှင်းလင်းချက် |
|---|---|
| Frontend | Client connection လက်ခံမည့် IP၊ port နှင့် ACL သတ်မှတ်ရာ |
| Backend | Request ပို့မည့် server group၊ algorithm နှင့် health check သတ်မှတ်ရာ |
| Layer 4 / TCP | TCP connection အဆင့်ဖြင့် ဖြန့်ဝေသည်။ HTTP URL ကို မခွဲပါ။ |
| Layer 7 / HTTP | HTTP host၊ path၊ header အလိုက် backend ရွေးနိုင်သည်။ HTTPS ကိုစစ်ရန် TLS terminate လုပ်ရမည်။ |
| roundrobin | Server weight အလိုက် အလှည့်ကျ ဖြန့်ဝေသည်။ |
| leastconn | Active connection နည်းသည့် server ကို weight ထည့်တွက်၍ ဦးစားပေးသည်။ |
| Health check | Server ကို အသုံးပြုနိုင်ခြင်းရှိမရှိ စစ်သည်။ TCP port တက်ရုံနှင့် application အဆင်ပြေသည်ဟု မဆိုလိုပါ။ |

Lab IP များကို ကိုယ့် VM များနှင့် အစားထိုးပါ။

| VM | IP | Port |
|---|---|---|
| HAProxy | 192.168.50.10 | 80, 443 |
| APP-01 | 192.168.50.21 | 8080 |
| APP-02 | 192.168.50.22 | 8080 |

<a name="installation"></a>

## 02 — Installation

sudo access၊ static IP၊ DNS/NTP၊ backend connectivity နှင့် console access ရှိရပါမယ်။ Port 80/443 ကို NGINX သို့မဟုတ် အခြား process သုံးနေသလား အရင်စစ်ပါ။

```bash
cat /etc/os-release
ip -br addr
sudo ss -lntp
sudo apt update
apt-cache policy haproxy
sudo apt install -y haproxy curl socat
haproxy -v
haproxy -vv
sudo systemctl status haproxy --no-pager
sudo cp -a /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.original
```

apt-cache policy က Ubuntu repository က တင်ပေးမည့် version ကို ပြပါတယ်။ haproxy -vv က build feature၊ OpenSSL၊ multiplexer စသည်ကို ပြပါတယ်။ Installed version နဲ့ကိုက်ညီတဲ့ configuration manual ကို ရွေးပါ။ Production မှာ package version နှင့် upgrade policy မှတ်တမ်းတင်ပါ။

<a name="http"></a>

## 03 — HTTP load balancing

APP VM နှစ်ခုမှာ port 8080 နဲ့ HTTP service ရှိရပါမယ်။ Lab အတွက် သီးခြား VM ပေါ်မှာ Python HTTP server ကို foreground ဖြင့်သာ စမ်းနိုင်ပါတယ်။ Production အတွက် မသုံးပါနှင့်။

APP-01:

```bash
mkdir -p ~/haproxy-lab
cd ~/haproxy-lab
echo APP-01 > index.html
echo OK > health
python3 -m http.server 8080 --bind 192.168.50.21
```

APP-02 တွင် APP-02 နှင့် 192.168.50.22 သို့ ပြောင်းပါ။ HAProxy VM ကနေ backend တိုက်ရိုက်စစ်ပါ။

```bash
curl -fsS http://192.168.50.21:8080/health
curl -fsS http://192.168.50.22:8080/health
sudoedit /etc/haproxy/haproxy.cfg
```

အောက်က standalone lab configuration ကို နမူနာယူပါ။ ရှိပြီးသား production config ကို တိုက်ရိုက် မထပ်ရေးပါနှင့်။

```haproxy
global
    log /dev/log local0
    user haproxy
    group haproxy
    stats socket /run/haproxy/admin.sock mode 600 level admin

defaults
    log global
    mode http
    option httplog
    timeout connect 5s
    timeout client 30s
    timeout server 30s

frontend fe_http
    bind :80
    default_backend be_app

backend be_app
    balance roundrobin
    option forwardfor
    option httpchk GET /health
    http-check expect status 200
    default-server inter 3s fall 3 rise 2
    server app01 192.168.50.21:8080 check
    server app02 192.168.50.22:8080 check
```

global က process နှင့် management socket ကို သတ်မှတ်တယ်။ defaults က frontend/backend အတွက် default protocol၊ logging နှင့် timeout များကို သတ်မှတ်တယ်။ bind က listen port ဖြစ်ပြီး default_backend က ပို့မယ့် backend group ဖြစ်တယ်။ fall 3 က check သုံးကြိမ်ဆက်တိုက် fail လျှင် DOWN၊ rise 2 က နှစ်ကြိမ်ဆက်တိုက် success လျှင် UP ဖြစ်စေတယ်။ inter 3s က health check interval ဖြစ်တယ်။ option forwardfor က X-Forwarded-For header ထည့်တယ်။ Backend တွင် trusted proxy policy သတ်မှတ်ပါ။

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl enable --now haproxy
sudo systemctl reload haproxy
sudo ss -lntp
for i in $(seq 1 6); do curl -fsS http://192.168.50.10/; done
```

APP-01 နှင့် APP-02 အဖြေများ တွေ့ရမယ်။ Backend တစ်စက်ရပ်ပြီး health check ပြည့်ချိန်နောက် ကျန်တဲ့ backend ဆီသာ request ရောက်ကြောင်း စမ်းပါ။

<a name="tcp"></a>

## 04 — TCP load balancing

HTTP မဟုတ်သော service များအတွက် TCP frontend/backend ကို သီးခြား port နှင့် ထည့်နိုင်ပါတယ်။ နမူနာ backend တွေမှာ TCP 9000 service ရှိရပါမယ်။

```haproxy
frontend fe_tcp
    bind :9000
    mode tcp
    option tcplog
    default_backend be_tcp

backend be_tcp
    mode tcp
    balance leastconn
    server tcp01 192.168.50.21:9000 check
    server tcp02 192.168.50.22:9000 check
```

TCP check က port connection ကိုသာ အဓိက စစ်ပါတယ်။ Database role၊ application response နှင့် protocol-specific check ကို သီးခြားသတ်မှတ်ဖို့ လိုနိုင်ပါတယ်။ Connection ရှိပြီးသားကို backend အသစ်ဆီ အလိုအလျောက် ပြောင်းပေးခြင်း မဟုတ်ပါ။

<a name="tls"></a>

## 05 — TLS termination

Organization approved CA ကနေ certificate နှင့် private key ယူပါ။ Lab self-signed certificate အတွက် [SSL/TLS guide](../cert-self-sign/Readme.md) ကို ဖတ်ပါ။ Certificate၊ intermediate chain နှင့် private key ကို HAProxy ဖတ်နိုင်သည့် PEM အဖြစ် ပြင်ရပါမယ်။ Path နှင့် permissions ကို သေချာစစ်ပါ။

```bash
sudo install -d -m 700 /etc/haproxy/certs
sudo sh -c 'umask 077; cat /path/to/fullchain.pem /path/to/private.key > /etc/haproxy/certs/app.pem'
```

path များကို actual certificate path သို့ ပြောင်းပါ။ Private key ကို repository ထဲ မသိမ်းပါနှင့်။ fe_http ကို redirect အဖြစ် ပြောင်းပြီး အောက်က TLS frontend ထည့်ပါ။

```haproxy
frontend fe_http
    bind :80
    http-request redirect scheme https code 301

frontend fe_https
    bind :443 ssl crt /etc/haproxy/certs/app.pem ssl-min-ver TLSv1.2
    http-request set-header X-Forwarded-Proto https
    default_backend be_app
```

ဒီဥပမာမှာ HAProxy နဲ့ backend ကြား HTTP ဖြစ်ပါတယ်။ Production policy အရ backend TLS နှင့် CA verification ထပ်လိုနိုင်ပါတယ်။ Config validate လုပ်ပြီး reload လုပ်ပါ။ Client မှ trusted CA ဖြင့် certificate စစ်ပါ။

<a name="stats"></a>

## 06 — Statistics dashboard

<img src="./assets/stats.svg" alt="Illustrative HAProxy statistics page" width="960" />

*HAProxy Statistics page ကို နားလည်ရန် ပြုလုပ်ထားသော နမူနာ UI ပုံသာ ဖြစ်ပါတယ်။ Official Screenshot သို့မဟုတ် live metrics မဟုတ်ပါ။*

```haproxy
listen stats_local
    bind 127.0.0.1:8404
    mode http
    stats enable
    stats uri /stats
    stats refresh 10s
    stats hide-version
```

Config test နှင့် reload ပြီးနောက် admin workstation မှ SSH tunnel ချိတ်ပါ။

```bash
ssh -N -L 8404:127.0.0.1:8404 admin@192.168.50.10
```

Browser မှ http://127.0.0.1:8404/stats သို့ ဝင်ပါ။ admin သည် actual SSH user နမူနာသာ ဖြစ်ပါတယ်။ Stats port ကို public Internet မဖွင့်ပါနှင့်။ UP/DOWN status၊ sessions၊ errors နဲ့ queue ကို စစ်နိုင်ပါတယ်။ Native stats page သည် full configuration management UI မဟုတ်ပါ။

```bash
echo 'show stat' | sudo socat - UNIX-CONNECT:/run/haproxy/admin.sock
echo 'show info' | sudo socat - UNIX-CONNECT:/run/haproxy/admin.sock
```

Admin socket သည် privileged control ဖြစ်သဖြင့် access ကန့်သတ်ပါ။

<a name="patroni"></a>

## 07 — PostgreSQL / Patroni

PostgreSQL write traffic ကို primary node ဆီသာ ပို့ရပါမယ်။ TCP 5432 port တက်ရုံနဲ့ primary/replica မခွဲနိုင်ပါ။ Patroni REST API role-aware health check လိုပါတယ်။ [PostgreSQL + Patroni guide](../postgresql/Readme.md) တွင် ရှိပြီးသား HAProxy integration နှင့် actual node IP များကို ကိုက်ညီအောင် ပြင်ပါ။

Lab နမူနာ — Patroni API port 8008၊ database port 5432:

```haproxy
frontend pg_write
    bind :5432
    mode tcp
    option tcplog
    default_backend pg_primary

backend pg_primary
    mode tcp
    option httpchk GET /primary
    http-check expect status 200
    default-server inter 3s fall 3 rise 2
    server db01 192.168.50.31:5432 check port 8008
    server db02 192.168.50.32:5432 check port 8008
    server db03 192.168.50.33:5432 check port 8008
```

Patroni endpoint status နှင့် database client connection ကို နှစ်မျိုးစလုံး စမ်းပါ။ Failover အတွင်း active connections ပြတ်နိုင်သဖြင့် application reconnect၊ transaction retry နှင့် data consistency စမ်းရပါမယ်။ Database port ကို approved network မှသာ ဝင်နိုင်အောင် firewall ထိန်းပါ။

<a name="uat"></a>

## 08 — Lab & UAT

| Test | Expected result |
|---|---|
| Config validation | haproxy -c အောင်မြင် |
| HTTP requests | Backend နှစ်ခုဆီ ဖြန့်ဝေ |
| Backend stop | Health check ပြည့်ချိန်နောက် DOWN၊ ကျန်တစ်စက်သို့ request ရောက် |
| Backend recovery | UP ပြန်ဖြစ်၊ request ပြန်ရ |
| All backends unavailable | HTTP 503၊ alert / escalation လုပ် |
| TLS | Valid certificate chain နှင့် hostname |
| Stats | Dashboard နှင့် actual backend state ကိုက်ညီ |
| Reload / rollback | Approved services ဆက်အလုပ်လုပ် |
| Patroni switchover (သုံးလျှင်) | Primary အသစ်သို့ connection အသစ် ရောက် |

UAT မှာ actual traffic volume၊ peak concurrency၊ timeout၊ latency၊ failure recovery time နှင့် application owner သတ်မှတ်ချက်များဖြင့် test လုပ်ပါ။ Test result၊ version၊ evidence၊ tester၊ pass/fail နှင့် approval မှတ်တမ်းတင်ပါ။

<a name="production"></a>

## 09 — Production & rollback

HAProxy VM တစ်စက်ပျက်ရင် service ပျက်နိုင်လို့ HA requirement ရှိလျှင် VM နှစ်စက်နှင့် VIP/Keepalived သို့မဟုတ် upstream HA load balancing ကို design လုပ်ပါ။ VIP failover၊ split-brain prevention၊ network reachability နှင့် failure tests ကို သီးခြား အတည်ပြုပါ။ ဒီ guide က single HAProxy lab ဖြစ်ပါတယ်။

VM နှစ်စက်ဖြင့် VIP failover ပြုလုပ်ရန် [Keepalived Installation & Operations](../keepalived/README.md) ကို ဖတ်ပါ။

Change မလုပ်မီ configuration backup ယူပါ။

```bash
sudo cp -a /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.pre-change
sudoedit /etc/haproxy/haproxy.cfg
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl reload haproxy
sudo systemctl is-active haproxy
sudo journalctl -u haproxy -n 50 --no-pager
```

Validation fail လျှင် reload မလုပ်ပါနှင့်။ Change ပြီးမှ service regression ဖြစ်လျှင် rollback:

```bash
sudo cp -a /etc/haproxy/haproxy.cfg.pre-change /etc/haproxy/haproxy.cfg
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl reload haproxy
```

Configuration အပြင် certificate၊ firewall၊ routing ပြောင်းထားလျှင် သက်ဆိုင်ရာ change plan အတိုင်း rollback လုပ်ပါ။ Production maintenance window၊ traffic drain နှင့် support owner လိုပါတယ်။

<a name="troubleshooting"></a>

## 10 — Troubleshooting

| Symptom | စစ်ရန် |
|---|---|
| HTTP 503 | Backend UP/DOWN၊ health path၊ status code၊ ACL |
| HTTP 502 | Backend response invalid ဖြစ်မဖြစ်၊ backend protocol နှင့် logs |
| HTTP 504 | Backend timeout၊ network latency၊ application performance |
| Bind error | ss -lntp၊ port conflict၊ interface IP |
| Backend DOWN | HAProxy VM မှ curl၊ route၊ firewall၊ health endpoint |
| TLS error | Certificate chain၊ SAN၊ expiry၊ key permissions |
| Logs မတွေ့ | journalctl နှင့် rsyslog/dev-log configuration |

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl status haproxy --no-pager
sudo journalctl -u haproxy --since '1 hour ago' --no-pager
sudo ss -lntp
curl -v --connect-timeout 5 http://192.168.50.21:8080/health
```

Request logs များကို syslog configuration အလိုက် သက်ဆိုင်ရာ log file တွင် စစ်ပါ။ Error တစ်ခုစီ၏ environment၊ root cause၊ fix၊ verification နှင့် rollback ကို မှတ်တမ်းတင်ပါ။

<a name="handover"></a>

## 11 — Operation handover

- [ ] VM/IP/VLAN/port mapping၊ network diagram
- [ ] Version၊ package source၊ approved configuration backup
- [ ] Health check criteria၊ monitoring dashboard၊ alert owner
- [ ] TLS renewal schedule နှင့် secret storage
- [ ] Daily backend status၊ queue၊ errors နှင့် latency review
- [ ] UAT evidence၊ failover/rollback test နှင့် known limitations
- [ ] Escalation contacts၊ change window နှင့် restore procedure

<a name="references"></a>

## References

- [HAProxy Community configuration manuals](https://docs.haproxy.org/)
- [Health checks](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/reliability/health-checks/)
- [Statistics dashboard](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/alerts-and-monitoring/statistics/)
- [PostgreSQL + Patroni](../postgresql/Readme.md)

[↑ မာတိကာ](#toc) · [Wiki root](../Readme.md)

# NGINX Load Balancer (Layer 7) — Manual Configuration Guide

> Ubuntu Server / Debian · NGINX Open Source · APT + systemd · HTTP / HTTPS

## 1. ရည်ရွယ်ချက်နဲ့ Architecture

<img src="https://blog.containerize.com/how-to-use-nginx-as-load-balancer-for-your-application/images/nginx-as-load-balancer.png" alt="Logo" width="1000">

Application replicas များအကြား HTTP/HTTPS request ဖြန့်ဝေရန်။

```text
Clients (HTTPS :443)
         |
   NGINX Load Balancer
         |
   +-----+-----+----------------+
   |           |                |
 APP-01      APP-02           APP-03
 :3000       :3000            :3000
```

ဒီ guide မှာ automation script မသုံးပါဘူး။ အဆင့်လိုက်လုပ်ပြီး configuration ကို `nano` နဲ့ ကိုယ်တိုင်ပြင်နိုင်ပါတယ်။ Ubuntu/Debian package ရဲ့ directory layout ကို အခြေခံထားပါတယ်။ တခြား OS၊ official nginx.org repository ဒါမှမဟုတ် Docker image သုံးရင် include path တွေ ကွာနိုင်ပါတယ်။

**နမူနာတန်ဖိုးတွေကို ကိုယ့် server အချက်အလက်နဲ့ အစားထိုးပါ။** `example.internal` နဲ့ `192.0.2.x` က ဥပမာအတွက်ပဲ ဖြစ်ပါတယ်။ ဒီ guide ကို သီးသန့်သုံးလို့ရသလို တစ်စက်တည်းမှာ role အားလုံး ပေါင်းသုံးလို့လည်း ရပါတယ်။ Domain, upstream name, log format name နဲ့ port တွေ မတိုက်မိဖို့တော့ သတိထားပါ။ Nginx ကို တစ်ကြိမ်ပဲ install လုပ်ဖို့လိုပါတယ်။

Layer 7 HTTP load balancing ကို အဓိကထားသည်။ Nginx သည် replica များသို့ request ဖြန့်ပေးသော်လည်း application data synchronization ဒါမှမဟုတ် database leader election မလုပ်ပေးပါ။ Nginx တစ်လုံးတည်းသည် single point of failure ဖြစ်နေသေးသည်။

## 2. Example Configuration Information

| Item | Example value |
|---|---|
| Nginx server IP | `192.0.2.10` |
| Domain / server_name | `lb.example.internal` |
| Site configuration name | `app-lb.conf` |
| Certificate name | `app-lb` |
| HTTPS | TCP 443 |
| HTTP redirect (optional) | TCP 80 |
| Certificate path | `/etc/ssl/local-certs/app-lb/server.crt` |
| Private key path | `/etc/ssl/local-certs/app-lb/server.key` |

Configuration ထဲက domain, IP နဲ့ file path တွေကို ကိုယ့်စက်နဲ့ ကိုက်အောင် ပြောင်းပါ။ Certificate name နဲ့ domain တူဖို့ မလိုပါဘူး။ ဒါပေမဲ့ certificate SAN ထဲမှာ အသုံးပြုမယ့် domain (IP နဲ့ တိုက်ရိုက် access လုပ်ရင် IP ပါ) ထည့်ထားရပါမယ်။

## 3. Pre-check နဲ့ Installation

Server OS၊ IP၊ port အသုံးပြုနေမှု စစ်ပါ။

```bash
cat /etc/os-release
ip -br -4 addr
sudo ss -lntp | grep -E ":(80|443)[[:space:]]"
```

Port 80/443 ကို Apache, Docker, HAProxy ဒါမှမဟုတ် အခြား process က အသုံးပြုနေရင် အရင်စစ်ဆေးပါ။ Running production service ကို အတည်မပြုဘဲ stop မလုပ်ပါနဲ့။

```bash
sudo apt update
sudo apt install nginx curl openssl -y
sudo systemctl enable --now nginx
nginx -v
sudo systemctl status nginx --no-pager
sudo nginx -t
```

Expected: `active (running)` နဲ့ `syntax is ok`, `test is successful`။ Installation ပုံမှန်မဟုတ်လျှင် `sudo journalctl -u nginx -n 80 --no-pager` နဲ့ စစ်ပါ။

## 4. Configuration Layout နဲ့ Backup

```text
/etc/nginx/
├── nginx.conf
├── conf.d/
│   └── app-pool.conf
├── sites-available/
│   └── app-lb.conf
└── sites-enabled/
    └── app-lb.conf -> /etc/nginx/sites-available/app-lb.conf

/etc/ssl/local-certs/app-lb/
├── server.crt
└── server.key
```

- `nginx.conf` သည် main configuration ဖြစ်ပါတယ်။ Existing file တစ်ခုလုံးကို overwrite လုပ်ရန် မလိုပါဘူး။
- Ubuntu package တွင် `conf.d/*.conf` နဲ့ `sites-enabled/*` ကို `http { ... }` ထဲမှ include လုပ်လေ့ရှိသည်။ `upstream` နဲ့ `log_format` တို့သည် `http` context တွင် ရှိရမည်။
- `sites-available/` ထဲမှာ file ရေးပြီး `sites-enabled/` ထဲသို့ symlink လုပ်မှ enable ဖြစ်ပါမည်။

```bash
sudo nginx -T
sudo ls -l /etc/nginx/sites-enabled/
sudo install -d -m 700 /var/backups/nginx-config
sudo cp -a /etc/nginx "/var/backups/nginx-config/nginx-$(date +%Y%m%d-%H%M%S)"
```

`nginx -T` သည် active configuration အားလုံးပြသနိုင်သောကြောင့် output တွင် sensitive information ရှိလျှင် မျှဝေခြင်းမလုပ်ပါနဲ့။ Fresh installation တွင် default welcome site မလိုတော့ရင် default symlink တစ်ခုတည်းကို ဖယ်ရှားနိုင်ပါတယ်။ Existing server တွင် default site ကို သုံးနေရင် မဖယ်ပါနဲ့။ ဒီအဆင့်က optional ပါ။

```bash
sudo ls -l /etc/nginx/sites-enabled/default
sudo unlink /etc/nginx/sites-enabled/default
```

Default file မရှိလျှင် `unlink` ကို ကျော်ပါ။ Config အသစ်ရေးပြီး စမ်းသပ်ပြီးမှ reload လုပ်ပါ။

## 5. Certificate ကို သီးသန့်ပြင်ဆင်ခြင်း

ယခင် Self-Signed Certificate Manual Guide အတိုင်း certificate ကို အရင်ထုတ်ထားပါ။ Nginx directory ထဲတွင် private key မသိမ်းဘဲ `/etc/ssl/local-certs/` ထဲတွင် သီးသန့်ထားမည်။

```bash
CERT_NAME="app-lb"
CERT_DNS="lb.example.internal"
CERT_IP="192.0.2.10"
CERT_DIR="/etc/ssl/local-certs/${CERT_NAME}"
printf "%s\n" "$CERT_NAME" "$CERT_DNS" "$CERT_IP" "$CERT_DIR"
```

Variable များကို same shell တွင် Run ပါ။ `read -rp` မသုံးထားပါ။ ကိုယ်တိုင် certificate ထုတ်ပြီးသားဆိုရင် ပြန်ထုတ်စရာ မလိုပါဘူး။

```bash
sudo ls -lah "$CERT_DIR"
sudo openssl x509 -in "$CERT_DIR/server.crt" -noout -subject -issuer -dates -ext subjectAltName
sudo openssl verify -purpose sslserver -verify_hostname "$CERT_DNS" -CAfile "$CERT_DIR/server.crt" "$CERT_DIR/server.crt"
```

Expected: certificate SAN မှာ domain မှန်ရမည်၊ verify output မှာ `OK` ဖြစ်ရမည်။ IP နဲ့လည်း access လုပ်ရန်လိုလျှင် `-verify_ip "$CERT_IP"` နဲ့ ထပ်စစ်ပါ။ ဤ verification နမူနာသည် direct self-signed leaf အတွက် ဖြစ်သည်။ Internal CA/public CA သုံးလျှင် သက်ဆိုင်ရာ CA chain နဲ့ verify လုပ်ပါ။

```bash
sudo chown root:root "$CERT_DIR" "$CERT_DIR/server.crt" "$CERT_DIR/server.key"
sudo chmod 700 "$CERT_DIR"
sudo chmod 644 "$CERT_DIR/server.crt"
sudo chmod 600 "$CERT_DIR/server.key"
```

Root အဖြစ် run သော Nginx master process က private key ကို ဖတ်နိုင်ပါတယ်။ Non-root Nginx/container deployment အတွက် permission ကို သီးခြားညှိရန်လိုပါသည်။ Private key ကို client သို့ မပို့ပါနဲ့။ Public-facing site အတွက် browser-trusted CA certificate/fullchain အသုံးပြုပါ။

## 6. Backend Servers စစ်ဆေးခြင်းနဲ့ Upstream Configuration

| Backend | IP:Port | Role |
|---|---|---|
| APP-01 | `192.0.2.21:3000` | Replica |
| APP-02 | `192.0.2.22:3000` | Replica |
| APP-03 | `192.0.2.23:3000` | Replica |

Replica သုံးလုံးသည် API version, data access, authentication/session behavior တူရမည်။ UAT နဲ့ Production ကို upstream pool တစ်ခုတည်းတွင် မထည့်ပါနဲ့။ Stateful session သုံးလျှင် shared session storage ဒါမှမဟုတ် application-supported sticky routing လိုနိုင်ပါတယ်။

Nginx server မှ backend တစ်လုံးချင်း test လုပ်ပါ။ `/health` ကို application မှာ အမှန်တကယ်ရှိသော health path နဲ့ ပြောင်းပါ။

```bash
curl -i --connect-timeout 3 --max-time 10 http://192.0.2.21:3000/health
curl -i --connect-timeout 3 --max-time 10 http://192.0.2.22:3000/health
curl -i --connect-timeout 3 --max-time 10 http://192.0.2.23:3000/health
```

Expected: application health response (ပုံမှန်အားနဲ့ 200)။ Backend စက်ပေါ်တွင် `sudo ss -lntp | grep ':3000'` စစ်ပါ။ Remote Nginx မှ access လိုရင် backend သည် private IP တွင် listen လုပ်ရမည်။ Firewall မှ Nginx IP များကိုသာ backend port ခွင့်ပြုပါ။

Upstream file ဆောက်ပါ။

```bash
sudo nano /etc/nginx/conf.d/app-pool.conf
```

```nginx
upstream app_pool {
    zone app_pool 64k;
    least_conn;

    server 192.0.2.21:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.23:3000 max_fails=2 fail_timeout=10s;

    keepalive 32;
}
```

| Directive | ရည်ရွယ်ချက် |
|---|---|
| `upstream app_pool` | Replica group name |
| `zone app_pool 64k` | Worker processes များအကြား upstream runtime state မျှဝေခြင်း |
| `least_conn` | Active connections အနည်းဆုံးရှိသည့် backend ကို ရွေးခြင်း (weights ပါထည့်တွက်သည်) |
| `max_fails=2` | သတ်မှတ်ကာလအတွင်း unsuccessful attempts နှစ်ကြိမ်ရရင် peer ကို ခေတ္တ unavailable သတ်မှတ်ရန် |
| `fail_timeout=10s` | Failure counting window နဲ့ unavailable period |
| `keepalive 32` | Worker တစ်ခုချင်း၏ idle upstream connection cache; total connection limit မဟုတ် |

Backend hostname/IP ပြောင်းလျှင် config update/test/reload လုပ်ပါ။ Default DNS names ကို config load အချိန် resolve လုပ်တတ်သည်; dynamic DNS အတွက် Nginx version နဲ့ resolver configuration စစ်ရမည်။

## 7. HTTPS Load Balancer Virtual Host

```bash
sudo nano /etc/nginx/sites-available/app-lb.conf
```

```nginx
log_format lb_access '$remote_addr $host $request_method $uri $status '
    'bytes=$body_bytes_sent rt=$request_time upstream=$upstream_addr '
    'us=$upstream_status uct=$upstream_connect_time urt=$upstream_response_time';

server {
    listen 80;
    server_name lb.example.internal;
    access_log /var/log/nginx/app-lb-access.log lb_access;
    return 301 https://lb.example.internal$request_uri;
}

server {
    listen 443 ssl;
    server_name lb.example.internal;

    ssl_certificate     /etc/ssl/local-certs/app-lb/server.crt;
    ssl_certificate_key /etc/ssl/local-certs/app-lb/server.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_session_cache shared:LB_TLS:10m;
    ssl_session_timeout 10m;
    ssl_session_tickets off;

    server_tokens off;
    access_log /var/log/nginx/app-lb-access.log lb_access;
    error_log  /var/log/nginx/app-lb-error.log warn;

    client_max_body_size 10m;
    client_header_timeout 15s;
    client_body_timeout 30s;
    send_timeout 30s;
    keepalive_timeout 30s;

    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header X-Forwarded-Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-Port $server_port;
    proxy_set_header Connection "";
    proxy_set_header Forwarded "";

    proxy_connect_timeout 5s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;
    proxy_request_buffering on;
    proxy_buffering on;
    proxy_cache off;

    proxy_next_upstream error timeout http_502 http_503 http_504;
    proxy_next_upstream_tries 2;
    proxy_next_upstream_timeout 10s;

    location = /_nginx_health {
        access_log off;
        default_type text/plain;
        return 200 "nginx ok\n";
    }

    location / {
        proxy_pass http://app_pool;
    }
}
```

| Directive | ရည်ရွယ်ချက် |
|---|---|
| `proxy_pass http://app_pool` | Request path/query ကို upstream replica group သို့ ပို့ခြင်း |
| `proxy_http_version 1.1` + `Connection ""` | HTTP upstream keepalive အသုံးပြုနိုင်ရန် |
| `X-Forwarded-*` | Client context ကို backend သို့ ပို့ရန် |
| `client_max_body_size 10m` | Application upload/API body အရွယ်အစား baseline |
| `proxy_connect_timeout 5s` | Backend connection establishment timeout |
| `proxy_read_timeout 60s` | Upstream read operations ကြား timeout; entire request deadline မဟုတ် |
| `proxy_next_upstream ...` | သတ်မှတ်ထားသော network/response failures တွင် အခြား peer ကို စမ်းရန် |
| `proxy_next_upstream_tries 2` | Initial attempt အပါအဝင် အများဆုံး upstream attempts နှစ်ကြိမ် |
| `proxy_next_upstream_timeout 10s` | Next-upstream retry window; end-to-end deadline မဟုတ် |

HTTP/TLS termination သည် Nginx ပေါ်မှာ ဖြစ်ပြီး sample upstream သည် trusted private network HTTP ဖြစ်သည်။ Sensitive traffic ဒါမှမဟုတ် untrusted network တွင် upstream TLS certificate verification လုပ်ပါ (Reverse Proxy Guide ရဲ့ HTTPS backend example ကြည့်ပါ)။

`X-Forwarded-For` ကို `$remote_addr` နဲ့ overwrite လုပ်ထားသည်မှာ direct edge တွင် client-supplied spoofed header ကို backend က မယုံစေရန် ဖြစ်သည်။ အရှေ့မှာ trusted proxy/Cloudflare ရှိလျှင် Real IP module တွင် trusted source CIDR များကို သီးသန့် သတ်မှတ်ပြီးမှ client IP chain ကို ပြင်ပါ။

Payment/POST/PATCH request များကို မလိုအပ်ဘဲ retry မလုပ်ပါနဲ့။ `non_idempotent` flag ကို မထည့်ထားပါ။ Nginx သည် request ကို upstream သို့ ပို့ပြီးသား non-idempotent methods အတွက် အများအားနဲ့ retry မလုပ်သော်လည်း exactly-once processing ကို အာမမခံနိုင်ပါ။ Critical transaction များအတွက် idempotency key နဲ့ application-level safeguards သုံးပါ; လိုအပ်လျှင် ထို location တွင် `proxy_next_upstream off;` သတ်မှတ်ပါ။

HTTP redirect block ကို API client က follow လုပ်မည်ဟု မယူဆပါနဲ့။ Client ကို HTTPS URL တိုက်ရိုက်သုံးစေပါ။ WebSocket/SSE အတွက် သီးခြား location/timeout များ လိုအပ်နိုင်သည်။

## 8. Configuration Enable, Test နဲ့ Reload

Config ထဲက domain၊ backend နဲ့ certificate path တွေ မှန်မမှန် အရင်စစ်ပါ။ ရှိပြီးသား config နဲ့ နာမည်တူနေရင် overwrite မလုပ်ခင် backup ယူထားပါ။

```bash
sudo ln -s /etc/nginx/sites-available/app-lb.conf /etc/nginx/sites-enabled/app-lb.conf
sudo ls -l /etc/nginx/sites-enabled/
sudo nginx -t
```

Symlink ရှိပြီးသားဆိုရင် `ln -s` ထပ်လုပ်ဖို့ မလိုပါဘူး။

Expected:

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

`nginx -t` OK မှ reload လုပ်ပါ။

```bash
sudo nginx -t && sudo systemctl reload nginx
sudo systemctl is-active nginx
sudo ss -lntp | grep -E ":(80|443)[[:space:]]"
```

`reload` က လက်ရှိ worker တွေကို graceful replacement လုပ်ပေးပါတယ်။ `restart` ကတော့ service ကို ရပ်ပြီး ပြန်ဖွင့်တာဖြစ်လို့ ပုံမှန် config change အတွက် မလိုပါဘူး။ `nginx -t` က syntax နဲ့ ဖတ်ရမယ့် file တွေကိုပဲ စစ်ပေးတာပါ။ Upstream ကို ချိတ်လို့ရမရ သီးသန့်စစ်ရပါမယ်။

## 9. DNS, Firewall နဲ့ Client Trust

Internal DNS server တွင် `lb.example.internal` ကို Nginx server IP `192.0.2.10` နဲ့ A record ထည့်ပါ (နမူနာကို actual values နဲ့ ပြောင်းပါ)။ DNS အဆင်ပြေမပြေ စစ်ရန် —

```bash
getent ahostsv4 lb.example.internal
```

DNS မတည်ဆောက်ရသေးရင် အောက်က `curl --resolve` နဲ့ အရင်စမ်းနိုင်သည်။ Client တစ်စက်အတွက်သာ `/etc/hosts` (Windows: `C:\Windows\System32\drivers\etc\hosts`) နဲ့ mapping ထည့်၍ test လုပ်နိုင်သည်။

Firewall: `sudo ufw status verbose` အရင်စစ်ပါ။ UFW သုံးနေသော server တွင် client network ဥပမာ `192.0.2.0/24` ကို **အမှန်တကယ် ခွင့်ပြုမယ့် CIDR နဲ့ ပြောင်းပြီး** သီးသန့် allow လုပ်နိုင်သည်။

```bash
sudo ufw status verbose
sudo ufw allow from 192.0.2.0/24 to any port 443 proto tcp
# Optional: HTTP-to-HTTPS redirect လိုအပ်မှ port 80 allow လုပ်ရန်
sudo ufw allow from 192.0.2.0/24 to any port 80 proto tcp
```

UFW inactive ဖြစ်နေရင် SSH allow rules နဲ့ maintenance plan မစစ်ဘဲ remote မှ `ufw enable` မလုပ်ပါနဲ့။ Network firewall/ACL တွင်လည်း client → Nginx TCP 443 (လိုလျှင် 80) ခွင့်ပြုရမည်။ Port 80 မှာ credentials မပို့ပါနဲ့။ HTTPS-only service အတွက် HTTP server block နဲ့ firewall rule ကို မသုံးဘဲ ထားနိုင်သည်။

Direct self-signed certificate အတွက် `server.crt` public certificate တစ်ခုတည်းကို authenticated channel နဲ့ client သို့ copy လုပ်ပြီး fingerprint စစ်ပါ။ Private key ကို မပို့ပါနဲ့။

```bash
sudo openssl x509 -in /etc/ssl/local-certs/app-lb/server.crt -noout -fingerprint -sha256
```

Client တွင် application-specific trust/CA file (`curl --cacert`) ဒါမှမဟုတ် OS/browser trust policy အတိုင်း ယုံကြည်မှု သတ်မှတ်ပါ။ Browser/OS အချို့တွင် direct self-signed leaf ကို system-wide CA အဖြစ် လက်မခံနိုင်ပါ။ အဲဒီလိုဖြစ်ရင် Internal Root CA က sign လုပ်ပေးသော server certificate သုံးပါ။ `curl -k` ကို production solution အဖြစ် မသုံးပါနဲ့။

## 10. End-to-end HTTPS Test

Nginx host ပေါ်မှာ local test — example domain နဲ့ SNI ကို မှန်စေရန် `--resolve` သုံးပါ။ Certificate directory mode 700 ဖြစ်သောကြောင့် local test ကို `sudo` နဲ့ Run ထားပါသည်။

```bash
sudo curl -i --resolve lb.example.internal:443:127.0.0.1 \
    --cacert /etc/ssl/local-certs/app-lb/server.crt \
    https://lb.example.internal/_nginx_health
```

Expected: `HTTP/1.1 200 OK` နဲ့ `nginx ok`။ **ဤ endpoint သည် Nginx process/HTTPS အခြေအနေကိုသာ စစ်ခြင်း ဖြစ်သည်။** Backend ဒါမှမဟုတ် website assets အားလုံး healthy ဖြစ်ကြောင်း မပြပါ။

HTTP redirect enable ထားလျှင် —

```bash
curl -I --resolve lb.example.internal:80:127.0.0.1 http://lb.example.internal/
```

Expected: `301 Moved Permanently` နဲ့ `Location: https://lb.example.internal/`။

Client machine မှ certificate public file ကို `./server.crt` အဖြစ် copy လုပ်ထားပြီး —

```bash
curl -i --resolve lb.example.internal:443:192.0.2.10 \
    --cacert ./server.crt https://lb.example.internal/
```

DNS record အလုပ်လုပ်ပြီးလျှင် `--resolve` မလိုပါဘူး။ Certificate expiry စစ်ရန် —

```bash
sudo openssl x509 -in /etc/ssl/local-certs/app-lb/server.crt -noout -dates
sudo openssl x509 -in /etc/ssl/local-certs/app-lb/server.crt -checkend 2592000 -noout
```

`2592000` သည် 30 ရက် ဖြစ်သည်။ Expiry နီးရင် certificate renewal/rotation ပြင်ဆင်ပါ။ Self-signed leaf အသစ်ဆိုရင် client trust ကိုလည်း update လုပ်ရန် လိုနိုင်ပါတယ်။

## 11. Load Balancing နဲ့ Failover Test

### 11.1 Distribution test

Backend များတွင် node name/hostname ပြသသော test response ရှိလျှင် output နဲ့ကြည့်နိုင်ပါတယ်။ မရှိလျှင် access log ထဲက `upstream=` ကို ကြည့်ပါ။

```bash
for i in $(seq 1 12); do
    sudo curl -sS --resolve lb.example.internal:443:127.0.0.1         --cacert /etc/ssl/local-certs/app-lb/server.crt         https://lb.example.internal/health
    echo
done
sudo tail -n 20 /var/log/nginx/app-lb-access.log
```

Expected: healthy replicas များထံ request ရောက်ကြောင်း log တွင် တွေ့ရပါမယ်။ `least_conn` သည် 1→2→3 အတိအကျအစဉ်လိုက် ပြန်လာမည်ဟု အာမမခံပါ။

### 11.2 Passive failover test

UAT ဒါမှမဟုတ် maintenance window မှာသာ ပြုလုပ်ပါ။ Backend သုံးလုံးထဲမှ APP-01 တစ်လုံးကို actual service manager နဲ့ ခေတ္တ stop လုပ်ပါ (ဥပမာ systemd service အမည်ကို သိရှိထားမှ ဒါမှမဟုတ် သက်ဆိုင်ရာ Docker container ကို သိရှိထားမှ)။ Production server ကို စမ်းသပ်ရန်အတွက် အလွယ်တကူ မရပ်ပါနဲ့။

1. APP-01 direct health check က fail ဖြစ်ပြီး APP-02/03 က 200 ဖြစ်ကြောင်း စစ်ပါ။
2. အထက်ပါ HTTPS test ကို ထပ်လုပ်ပါ။
3. Access log မှ `upstream` နဲ့ `us` တန်ဖိုးများ စစ်ပါ။ Failure ပထမပိုင်းတွင် retry ဒါမှမဟုတ် failed response တချို့ ဖြစ်နိုင်သည်။
4. APP-01 ကို ပြန် start လုပ်ပါ။ Direct health check ပြန်အောင်မြင်ရမည်။
5. `fail_timeout` ကာလပြီးနောက် live requests အောက်တွင် recovered node ထံ traffic ပြန်ဝင်လာကြောင်း စစ်ပါ။

Open Source Nginx တွင် ဤ config သည် **passive health checks** ဖြစ်သည်။ Background မှ `/health` ကို ပုံမှန်စစ်နေခြင်း မဟုတ်ပါဘူး။ Native periodic active HTTP health check directive `health_check` ကို NGINX Plus လိုအပ်သည်။ External monitoring (ဥပမာ Zabbix/Prometheus) နဲ့ health alerting ထပ်ထည့်နိုင်ပါတယ်။ `max_fails`/`fail_timeout` သည် upstream တစ်လုံးတည်းရှိလျှင် သက်ရောက်မှုမရှိနိုင်ပါ။

## 12. Load Balancing Methods — လိုအပ်သည့် တစ်မျိုးကိုသာ ရွေးပါ

`/etc/nginx/conf.d/app-pool.conf` ထဲက `upstream` block ကို လိုအပ်သလို ပြောင်းပါ။ Methods များကို အတူတူ မထည့်ပါနဲ့။

### Round Robin (default)

```nginx
upstream app_pool {
    zone app_pool 64k;
    server 192.0.2.21:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.23:3000 max_fails=2 fail_timeout=10s;
    keepalive 32;
}
```

### Weighted Round Robin (capacity မတူလျှင်)

```nginx
upstream app_pool {
    zone app_pool 64k;
    server 192.0.2.21:3000 weight=2 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:3000 weight=1 max_fails=2 fail_timeout=10s;
    server 192.0.2.23:3000 weight=1 max_fails=2 fail_timeout=10s;
    keepalive 32;
}
```

### Active / Backup (traffic ကို primary များသို့ ဦးစားပေးရန်)

```nginx
upstream app_pool {
    zone app_pool 64k;
    server 192.0.2.21:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.23:3000 backup;
    keepalive 32;
}
```

### IP hash

```nginx
upstream app_pool {
    zone app_pool 64k;
    ip_hash;
    server 192.0.2.21:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:3000 max_fails=2 fail_timeout=10s;
    server 192.0.2.23:3000 max_fails=2 fail_timeout=10s;
    keepalive 32;
}
```

IP hash သည် client IP အပေါ်မူတည်၍ peer ကို ရွေးသည်။ NAT/proxy နောက်တွင် client အများစု IP တူနိုင်ပြီး load မညီနိုင်ပါ။ Session persistence ကို အပြည့်အဝ မအာမခံပါ။ `backup` ကို `ip_hash` နဲ့ မပေါင်းပါနဲ့။

## 13. Optional — Layer 4 TCP Load Balancing

TCP connection ကို ဖြန့်ဝေခြင်းသည် HTTP request ကို ဖြန့်ဝေခြင်းနဲ့ မတူပါ။ ဤ section သည် **ထပ်တိုး ရွေးချယ်နိုင်သော TCP example** ဖြစ်ပြီး Layer 7 main config အတွက် မလိုအပ်ပါ။ TCP protocol တူသော replicas နှစ်လုံးကို ဥပမာယူထားသည်။ PostgreSQL primary/replica write traffic အတွက် generic TCP round robin မသုံးပါနဲ့။ Patroni-aware routing/HAProxy စသည့် role-aware solution လိုပါသည်။

Ubuntu/Debian package တွင် stream module ရှိမရှိစစ်ပါ။ Dynamic module မရှိလျှင် distro package နဲ့ ထည့်ပါ။

```bash
nginx -V 2>&1 | grep -- --with-stream
ls -l /etc/nginx/modules-enabled/
apt-cache policy libnginx-mod-stream
# Module လိုအပ်မှ
sudo apt install libnginx-mod-stream -y
sudo nginx -t
```

`stream` block သည် `http` block အပြင်၊ main context တွင် ရှိရမည်။ `/etc/nginx/conf.d/` သည် http context ဖြစ်သောကြောင့် stream config ကို ထိုထဲတွင် မထားပါနဲ့။ `/etc/nginx/nginx.conf` ကို backup ယူထားပြီး `stream` block ရှိပြီးသားဆို duplicate မလုပ်ပါနဲ့။

```bash
sudo install -d -m 755 /etc/nginx/stream.d
sudo nano /etc/nginx/nginx.conf
```

```nginx
stream {
    include /etc/nginx/stream.d/*.conf;
}
```

Main context (ဥပမာ http block အပိတ် brace ပြီးနောက်) တွင် ထည့်ပါ။

```bash
sudo nano /etc/nginx/stream.d/tcp-app.conf
```

```nginx
upstream tcp_app_pool {
    zone tcp_app_pool 64k;
    least_conn;
    server 192.0.2.21:9000 max_fails=2 fail_timeout=10s;
    server 192.0.2.22:9000 max_fails=2 fail_timeout=10s;
}

server {
    listen 9000;
    proxy_pass tcp_app_pool;
    proxy_connect_timeout 5s;
    proxy_timeout 60s;
    proxy_next_upstream on;
    proxy_next_upstream_tries 2;
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
sudo ss -lntp | grep ':9000'
# Client side (netcat installed ဖြစ်မှ)
nc -vz 192.0.2.10 9000
```

TCP port ကို လိုအပ်သော source များအတွက်သာ firewall allow လုပ်ပါ။ `nc` သည် TCP connection တည်ဆောက်နိုင်မှုကိုသာ စစ်သည်။ Application protocol test ထပ်လုပ်ပါ။ Existing connection ကို backend တစ်လုံးမှ အခြား backend သို့ seamless migration မလုပ်ပေးနိုင်ပါ။ Main example သည် TCP passthrough ဖြစ်ပြီး Nginx က TLS terminate မလုပ်ပါ။ TLS လိုရင် backend service က TLS ကို စီမံရမည်။

## 14. Production Checklist နဲ့ Nginx HA

- Replica များတွင် same release, shared state, correct health endpoint ရှိရမည်။
- Backend port များကို LB nodes မှသာ ခွင့်ပြုပါ။ Sensitive data အတွက် upstream TLS ကို verify လုပ်ပါ။
- Worker processes/worker connections, OS file descriptor limits, upstream connection capacity တို့ကို load test နဲ့ tune လုပ်ပါ။ `keepalive 32` သည် worker တစ်ခုချင်း၏ idle cache ဖြစ်သည်။
- `worker_processes auto;` က Ubuntu default တွင် ရှိတတ်သည်။ `sudo nginx -T` နဲ့ `systemctl show nginx -p LimitNOFILE` စစ်ပါ။
- Load balancer တစ်လုံးပျက်လျှင် service တစ်ခုလုံး မပျက်စေရန် Nginx nodes နှစ်လုံး + Keepalived VIP (network supports VRRP) ဒါမှမဟုတ် managed redundant LB အသုံးပြုပါ။
- VIP ကို client domain တွင် resolve လုပ်ပြီး nodes နှစ်လုံး၌ TLS/config တူညီစွာ စီမံပါ။ Keepalived health check မှ Nginx listen/HTTPS health ကို စစ်ပါ; backend readiness ကို သီးခြားစောင့်ကြည့်ပါ။
- Change window, backup, monitoring နဲ့ rollback plan ရှိရမည်။

Keepalived configuration ကို ဤ Nginx guide ထဲတွင် မထည့်ထားပါ။ Actual topology, VIP, VRRP interface နဲ့ failover policy အပေါ်မူတည်၍ သီးခြားတည်ဆောက်ရန် ဖြစ်သည်။

## 15. Logs နဲ့ Troubleshooting

```bash
sudo tail -F /var/log/nginx/app-lb-access.log
# အခြား terminal မှာ
sudo tail -F /var/log/nginx/app-lb-error.log
sudo journalctl -u nginx -n 80 --no-pager
```

Access log တွင် client IP, host, method, path (`$uri`), response status နဲ့ timing ပါသည်။ Query string, authorization header, request body, cookies မပါအောင် custom format သုံးထားပါသည်။ URL path ထဲတွင် sensitive data ပါနိုင်သေးပြီး error log တွင် request detail ပါနိုင်သောကြောင့် logs ကို restricted access ပေးပါ။ Production တွင် `debug` log ကို အမြဲမဖွင့်ထားပါနဲ့။ Log rotation စစ်ရန် `sudo ls -l /etc/logrotate.d/nginx`။

| Symptom | စစ်ဆေးရန် / ဖြေရှင်းရန် |
|---|---|
| Connection refused | `sudo ss -lntp` နဲ့ `systemctl status nginx` စစ်ပါ။ |
| Connection timeout | Network route, firewall/ACL, UFW နဲ့ listen IP စစ်ပါ။ |
| Address already in use | Port 80/443 ကို သုံးနေသည့် process ကို `ss` နဲ့ရှာပါ။ |
| `cannot load certificate` | File path, permission, valid PEM နဲ့ certificate/private key pair စစ်ပါ။ |
| Certificate untrusted / name mismatch | Client trust, SAN, correct DNS/SNI, expiry ကို စစ်ပါ။ |
| Default page / wrong site | `server_name`, Host/SNI, DNS, enabled sites နဲ့ duplicate config စစ်ပါ။ |
| 502 Bad Gateway | Backend IP/port, listen address, protocol, upstream TLS နဲ့ error log စစ်ပါ။ |
| 504 Gateway Timeout | Backend latency, network loss, `proxy_read_timeout` စစ်ပါ။ |
| `no live upstreams` | Backends အားလုံး unavailable ဖြစ်မဖြစ်၊ fail settings စစ်ပါ။ |
| Load မညီ | `least_conn`, weights, workload duration, persistent session နဲ့ actual upstream log စစ်ပါ။ |

Access log တွင် `upstream=192.0.2.21:3000` နဲ့ `us=200` ကဲ့သို့ ပြရမည်။ Retry ဖြစ်လျှင် upstream addresses/status များစွာ ပါနိုင်သည်။ `/_nginx_health` 200 ဖြစ်သော်လည်း upstream အားလုံးပျက်နေနိုင်ကြောင်း သတိပြုပါ။

## 16. Routine Operations နဲ့ Rollback

```bash
sudo nginx -t
sudo nginx -t && sudo systemctl reload nginx
sudo systemctl status nginx --no-pager
sudo journalctl -u nginx -n 50 --no-pager
```

Configuration ပြောင်းတိုင်း `nginx -t` အောင်မြင်မှ reload လုပ်ပါ။ အရင် backup ကို ပြန်သုံးမည်ဆို `/var/backups/nginx-config/nginx-.../` ထဲမှ **ပြောင်းထားသည့် file များကိုသာ** မူရင်းနေရာသို့ copy ပြန်လုပ်ပြီး test/reload လုပ်ပါ။

Site အသစ်ကြောင့် ပြဿနာဖြစ်ရင် enable link ကိုသာ ဖယ်ပါ (config file နဲ့ certificate မပျက်ပါ) —

```bash
sudo unlink /etc/nginx/sites-enabled/app-lb.conf
sudo nginx -t && sudo systemctl reload nginx
```

Existing site များတွင် shared config/reference များကို မဖျက်ပါနဲ့။ Load balancer upstream ကို သီးခြား file ထည့်ထားလျှင် လိုအပ်မှ backup ယူပြီး include directory ပြင်ပသို့ ရွှေ့ပါ။ Nginx ကို uninstall/reinstall လုပ်ရင် `/etc/ssl/local-certs/` နဲ့ website deployment files ကို သီးခြားထိန်းသိမ်းပါ။

## 17. References

- [Ubuntu Server — Install Nginx](https://ubuntu.com/server/docs/how-to/web-services/install-nginx/)
- [NGINX Beginner’s Guide](https://nginx.org/en/docs/beginners_guide.html)
- [NGINX — Configuring HTTPS Servers](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [NGINX HTTP Core Module](https://nginx.org/en/docs/http/ngx_http_core_module.html)
- [NGINX HTTP SSL Module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html)
- [HTTP Load Balancing](https://nginx.org/en/docs/http/load_balancing.html)
- [HTTP Upstream Module](https://nginx.org/en/docs/http/ngx_http_upstream_module.html)
- [HTTP Proxy Module](https://nginx.org/en/docs/http/ngx_http_proxy_module.html)
- [Stream Proxy Module](https://nginx.org/en/docs/stream/ngx_stream_proxy_module.html)
- [Stream Upstream Module](https://nginx.org/en/docs/stream/ngx_stream_upstream_module.html)

> Main configuration templates သည် NGINX Open Source အတွက် ဖြစ်သည်။ Version-specific feature မသုံးမီ `nginx -V` စစ်ပါ။ မိမိ server တွင် port, certificate, firewall, application behavior တို့ကို သီးခြား verify လုပ်ရပါမယ်။

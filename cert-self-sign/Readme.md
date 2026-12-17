![SSL/TLS representative icon](../assets/project-icons/lock-header.svg)

# Self-Signed SSL/TLS Certificate — Manual Configuration Guide

OpenSSL ဖြင့် self-signed TLS certificate ထုတ်ခြင်း၊ client trust နှင့် service configuration အတွက် လမ်းညွှန်။

> Ubuntu / Debian · OpenSSL · Reusable for any service

## မာတိကာ (Table of Contents)

- [English overview](#toc-section-1)
- [ရည်ရွယ်ချက်](#toc-section-2)
- [1. Certificate Directory Structure](#toc-section-3)
- [2. OpenSSL Installation](#toc-section-4)
- [3. Certificate Name, Domain Name နဲ့ Server IP သတ်မှတ်ခြင်း](#toc-section-5)
- [4. Self-Signed Certificate ထုတ်ခြင်း](#toc-section-6)
- [5. File Permission သတ်မှတ်ခြင်း](#toc-section-7)
- [6. Certificate Information စစ်ဆေးခြင်း](#toc-section-8)
- [7. နောက်ပိုင်း Nginx မှာ အသုံးပြုမယ့် Path](#toc-section-9)
- [8. Client Trust](#toc-section-10)
- [9. ရေရှည်အတွက် အကြံပြုချက်](#toc-section-11)

<a name="toc-section-1"></a>

## English overview

A reusable operational guide for generating self-signed TLS certificates using OpenSSL, separating certificate storage from application installation, setting private-key permissions, verifying subject alternative names and expiry, and establishing client trust. Intended for controlled lab and internal service environments. For managed enterprise trust at scale, prefer certificates issued by an approved internal CA; for public endpoints, use an appropriate publicly trusted CA. The detailed procedures below are written in Myanmar.

<a name="toc-section-2"></a>

## ရည်ရွယ်ချက်

Nginx install လုပ်တာနဲ့ certificate ထုတ်တာကို သီးသန့်ခွဲထားဖို့ ဒီ guide ကို ရေးထားပါတယ်။ Nginx ကို remove လုပ်တာ၊ reinstall လုပ်တာမျိုးရှိရင် certificate directory မဖျက်ထားသရွေ့ ရှိပြီးသား certificate နဲ့ private key ကို ပြန်သုံးလို့ရပါတယ်။

Application၊ API server ဒါမှမဟုတ် internal service တစ်ခုအတွက် certificate ထုတ်ချင်ရင် certificate name၊ domain နဲ့ IP ကို ပြောင်းပြီး ဒီ guide ကို ပြန်သုံးလို့ရပါတယ်။

သီးသန့် script install လုပ်ဖို့ မလိုပါဘူး။ အောက်က command တွေကို terminal တစ်ခုတည်းမှာ အစဉ်လိုက် run ပါ။

<a name="toc-section-3"></a>

## 1. Certificate Directory Structure

Certificate တွေကို `/etc/nginx/ssl/` ထဲမှာ မထားဘဲ `/etc/ssl/local-certs/` အောက်မှာ service တစ်ခုချင်းစီအလိုက် directory ခွဲထားပါမယ်။

```text
/etc/ssl/
└── local-certs/
    ├── <certificate-name>/
    │   ├── server.crt
    │   └── server.key
    └── <another-certificate-name>/
        ├── server.crt
        └── server.key
```

| File | Description |
|---|---|
| `server.crt` | SSL/TLS Certificate — Client များထံ Trust အတွက် ဖြန့်ဝေနိုင်သည်။ |
| `server.key` | Private Key — လျှို့ဝှက်ထားရန် လိုအပ်သည်။ |

<a name="toc-section-4"></a>

## 2. OpenSSL Installation

```bash
sudo apt update
sudo apt install openssl -y
```

Version စစ်ပါ။

```bash
openssl version
```

Certificate သိမ်းမယ့် Parent Directory ဆောက်ပါ။

```bash
sudo install -d -o root -g root -m 755 /etc/ssl/local-certs
```

<a name="toc-section-5"></a>

## 3. Certificate Name, Domain Name နဲ့ Server IP သတ်မှတ်ခြင်း

Server IP Address ကို အရင်စစ်ပါ။

```bash
ip -br -4 addr
```

Certificate ထုတ်မယ့် Service အတွက် အောက်ပါ Information များ ထည့်ပါ။

```bash
read -rp "Certificate Name: " CERT_NAME
read -rp "Domain Name: " CERT_DNS
read -rp "Server IP: " CERT_IP
```

ဥပမာ —

| Input | Example |
|---|---|
| Certificate Name | `api-dev` |
| Domain Name | `api.example.internal` |
| Server IP | `192.0.2.10` |

Certificate Name တွင် စာလုံး၊ ဂဏန်း၊ hyphen (`-`) နဲ့ underscore (`_`) သာ အသုံးပြုပါ။ Space၊ `/` နဲ့ `..` မထည့်ပါနဲ့။ Domain Name တွင် `https://`၊ Port ဒါမှမဟုတ် URL Path မထည့်ပါနဲ့။ Server IP သည် Client က အသုံးပြုမယ့် တကယ့် IP ဖြစ်ရပါမယ်။ ဥပမာ IP နဲ့ Domain ကို တိုက်ရိုက်မသုံးဘဲ ကိုယ့်တန်ဖိုးတွေ ထည့်ပါ။

Certificate Directory ကို သတ်မှတ်ပါ။

```bash
CERT_DIR="/etc/ssl/local-certs/${CERT_NAME}"
```

သတ်မှတ်ထားသော Information များ မှန်ကန်ကြောင်း ပြန်စစ်ပါ။

```bash
echo "Certificate Name: ${CERT_NAME}"
echo "Domain Name: ${CERT_DNS}"
echo "Server IP: ${CERT_IP}"
echo "Certificate Directory: ${CERT_DIR}"
```

Certificate Directory ဆောက်ပါ။

```bash
sudo install -d -o root -g root -m 700 "${CERT_DIR}"
```

```bash
sudo ls -lah "${CERT_DIR}"
```

> **သတိပြုရန်:** `server.crt` ဒါမှမဟုတ် `server.key` ရှိပြီးသားဆိုရင် နောက်အဆင့်ကို မလုပ်သေးပါနဲ့။ Certificate အသစ်ထုတ်ရန် နာမည်အသစ်သတ်မှတ်ပါ၊ ဒါမှမဟုတ် ရှိပြီးသား Certificate နဲ့ Key ကို လုံခြုံစွာ Backup လုပ်ပြီး Rotation အဖြစ် ဆောင်ရွက်ပါ။ Shell အသစ်ဖွင့်လျှင် အပေါ်က variable တွေကို ပြန်သတ်မှတ်ရန် လိုပါသည်။

<a name="toc-section-6"></a>

## 4. Self-Signed Certificate ထုတ်ခြင်း


<img src="../assets/guide-diagrams/tls-workflow.svg" alt="Self-signed TLS workflow — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://docs.openssl.org/)

Domain Name နဲ့ IP Address နှစ်မျိုးလုံးနဲ့ အသုံးပြုနိုင်ရန် `subjectAltName` (SAN) ထည့်ပြီး Certificate ထုတ်ပါ။

```bash
sudo openssl req -x509 \
    -newkey rsa:3072 \
    -sha256 \
    -days 365 \
    -noenc \
    -keyout "${CERT_DIR}/server.key" \
    -out "${CERT_DIR}/server.crt" \
    -subj "/CN=${CERT_DNS}" \
    -addext "subjectAltName=DNS:${CERT_DNS},DNS:localhost,IP:${CERT_IP},IP:127.0.0.1" \
    -addext "basicConstraints=critical,CA:FALSE" \
    -addext "keyUsage=critical,digitalSignature,keyEncipherment" \
    -addext "extendedKeyUsage=serverAuth"
```

| Configuration | Value |
|---|---|
| Algorithm | RSA |
| Key Size | 3072 bits |
| Signature | SHA-256 |
| Validity | 365 days |
| Certificate Type | Self-Signed X.509 |
| Purpose | TLS Server Authentication |
| Basic Constraints | CA:FALSE |
| SAN | Domain Name, IP Address, localhost, 127.0.0.1 |

Certificate သက်တမ်း ပြောင်းချင်ရင် `-days 365` နေရာတွင် လိုအပ်သည့် ရက်အရေအတွက် ထည့်နိုင်ပါတယ်။

`subjectAltName (SAN)` သည် Client က HTTPS နဲ့ ခေါ်သည့် Domain Name ဒါမှမဟုတ် IP Address နဲ့ Certificate Identity ကိုက်ညီကြောင်း စစ်ဆေးရန် အသုံးပြုပါသည်။

`-noenc` သည် Private Key ကို Passphrase မပါဘဲ ထုတ်ပေးခြင်း ဖြစ်သည်။ Service က unattended restart လုပ်နိုင်သော်လည်း Private Key File ကို Permission နဲ့ Backup Security နဲ့ ကာကွယ်ရန် လိုအပ်သည်။

> OpenSSL 1.1.1 တွင် `-noenc` အစား `-nodes` ကို သုံးပါ။ အပေါ်က command ကို OpenSSL 3.x အတွက် ရေးထားပါသည်။

### SAN ကို လိုအပ်သလို ပြောင်းသုံးခြင်း (Optional)

အပေါ်က command တွင် `-subj` နဲ့ `-addext "subjectAltName=..."` အပိုင်းကိုသာ လိုအပ်သလို ပြင်နိုင်ပါတယ်။ မသုံးမယ့် DNS/IP တန်ဖိုးများကို မထည့်ပါနဲ့။

**Domain Name only**

```bash
-subj "/CN=${CERT_DNS}" \
-addext "subjectAltName=DNS:${CERT_DNS}"
```

**IP Address only**

```bash
-subj "/CN=${CERT_IP}" \
-addext "subjectAltName=IP:${CERT_IP}"
```

**Multiple Domain Names / IP Addresses**

```bash
-subj "/CN=api.example.internal" \
-addext "subjectAltName=DNS:api.example.internal,DNS:api-uat.example.internal,IP:192.0.2.10,IP:192.0.2.11"
```

ဤ Code Blocks များသည် Command အပြည့်အစုံ မဟုတ်ပါဘူး။ အထက်ပါ `openssl req` Command ၏ သက်ဆိုင်ရာ Options နှစ်ခုကို အစားထိုးသုံးရန် ဥပမာများ ဖြစ်ပါတယ်။ တခြား Options များကို မပြောင်းဘဲ ထားနိုင်ပါတယ်။

<a name="toc-section-7"></a>

## 5. File Permission သတ်မှတ်ခြင်း

Certificate နဲ့ Private Key ကို root ပိုင်ဆိုင်မှုနဲ့ သိမ်းဆည်းပါ။

```bash
sudo chown root:root "${CERT_DIR}/server.key"
sudo chown root:root "${CERT_DIR}/server.crt"

sudo chmod 600 "${CERT_DIR}/server.key"
sudo chmod 644 "${CERT_DIR}/server.crt"
sudo chmod 700 "${CERT_DIR}"
```

Permission စစ်ပါ။

```bash
sudo ls -lah "${CERT_DIR}/"
```

Expected Permission (အရေးကြီးသော အပိုင်း) —

```text
-rw-r--r-- root root server.crt
-rw------- root root server.key
```

Directory Permission —

```bash
sudo ls -ld "${CERT_DIR}"
```

```text
drwx------ root root ... <certificate-name>
```

ဤ Permission များသည် root နဲ့ Certificate ဖတ်နိုင်သော Host-based Nginx ကဲ့သို့ Service အတွက် ဖြစ်ပါတယ်။ Non-root Service ဒါမှမဟုတ် Container သို့ တိုက်ရိုက်အသုံးပြုမည်ဆိုရင် သက်ဆိုင်ရာ Service Account အတွက်သာ လိုအပ်သည့် Read/Traverse Permission သီးခြားသတ်မှတ်ပါ။ Private Key ကို `644` ဒါမှမဟုတ် `777` မပေးပါနဲ့။

<a name="toc-section-8"></a>

## 6. Certificate Information စစ်ဆေးခြင်း

### 6.1. Certificate Details

```bash
sudo openssl x509 \
    -in "${CERT_DIR}/server.crt" \
    -noout \
    -subject \
    -issuer \
    -dates \
    -ext subjectAltName
```

စစ်ဆေးရန် —

- Subject နဲ့ Issuer — Self-Signed ဖြစ်သောကြောင့် တူညီရမည်။
- `notBefore` နဲ့ `notAfter` — Certificate သက်တမ်း။
- `X509v3 Subject Alternative Name` — လိုအပ်သော DNS နဲ့ IP Address များ ပါရမည်။

### 6.2. Certificate Verification

```bash
sudo openssl verify \
    -check_ss_sig \
    -purpose sslserver \
    -CAfile "${CERT_DIR}/server.crt" \
    "${CERT_DIR}/server.crt"
```

Expected Output —

```text
/etc/ssl/local-certs/<certificate-name>/server.crt: OK
```

### 6.3. Domain Name Verification

```bash
sudo openssl verify \
    -purpose sslserver \
    -verify_hostname "${CERT_DNS}" \
    -CAfile "${CERT_DIR}/server.crt" \
    "${CERT_DIR}/server.crt"
```

### 6.4. IP Address Verification

```bash
sudo openssl verify \
    -purpose sslserver \
    -verify_ip "${CERT_IP}" \
    -CAfile "${CERT_DIR}/server.crt" \
    "${CERT_DIR}/server.crt"
```

Domain/IP Verification တွင် သက်ဆိုင်ရာ SAN ပါဝင်ရင် `OK` ပြရပါမယ်။ Domain-only ဒါမှမဟုတ် IP-only Certificate ဖြစ်လျှင် သက်ဆိုင်သည့် Verification ကိုသာ Run ပါ။

### 6.5. Certificate Expiry Check

```bash
sudo openssl x509 \
    -in "${CERT_DIR}/server.crt" \
    -noout -enddate
```

နောက်ရက် 30 အတွင်း Expire ဖြစ်မဖြစ် စစ်ရန် —

```bash
sudo openssl x509 \
    -in "${CERT_DIR}/server.crt" \
    -noout -checkend 2592000
```

<a name="toc-section-9"></a>

## 7. နောက်ပိုင်း Nginx မှာ အသုံးပြုမယ့် Path

Nginx Configuration တွင် အောက်ပါအတိုင်း Certificate File နဲ့ Private Key File ကို ရည်ညွှန်းနိုင်ပါတယ်။

```nginx
ssl_certificate     /etc/ssl/local-certs/<certificate-name>/server.crt;
ssl_certificate_key /etc/ssl/local-certs/<certificate-name>/server.key;
```

ဥပမာ Certificate Name ကို `api-dev` သတ်မှတ်ခဲ့ရင် —

```nginx
ssl_certificate     /etc/ssl/local-certs/api-dev/server.crt;
ssl_certificate_key /etc/ssl/local-certs/api-dev/server.key;
```

`<certificate-name>` နေရာကို တကယ်သတ်မှတ်ထားသည့် Directory Name နဲ့ အစားထိုးရပါမယ်။ Bash Variable ကို Nginx Configuration ထဲသို့ တိုက်ရိုက် Copy မထည့်ပါနဲ့။

အခုအဆင့်တွင် Nginx Installation နဲ့ Configuration လုပ်ရန် မလိုသေးပါ။ Certificate နဲ့ Key ထုတ်၍ စစ်ဆေးပြီး သီးခြားသိမ်းထားရုံသာ ဖြစ်ပါတယ်။

<a name="toc-section-10"></a>

## 8. Client Trust

Self-Signed Certificate သည် Public CA မှ Sign လုပ်ထားခြင်း မဟုတ်သနဲ့ Browser ဒါမှမဟုတ် Application က အလိုအလျောက် Trust လုပ်မည် မဟုတ်ပါဘူး။

Client ကို Certificate File (`server.crt`) သာ လုံခြုံသော Channel နဲ့ ဖြန့်ဝေပြီး Client က ထောက်ပံ့သော Trust Configuration ကို အသုံးပြုပါ။ Private Key (`server.key`) ကို Client များထံ မပေးပါနဲ့။

HTTPS Service တည်ဆောက်ပြီးနောက် Client က Certificate File ကို ရရှိထားရင် `curl` နဲ့ အောက်ပါအတိုင်း စစ်နိုင်ပါတယ်။

```bash
curl --cacert ./server.crt https://api.example.internal/
```

Domain ကို မိမိသတ်မှတ်ထားသော Domain Name နဲ့ အစားထိုးပါ။ Domain က သက်ဆိုင်ရာ Server သို့ Resolve ဖြစ်ရန်နဲ့ HTTPS Service Running ဖြစ်ရန် လိုပါသည်။

`curl -k` ကို ယာယီ Troubleshooting အတွက်သာ သုံးသင့်ပါသည်။ Production Application တွင် Certificate Verification ကို Disable မလုပ်ပါနဲ့။ Client အချို့သည် Self-Signed Leaf Certificate ကို Trust Anchor အဖြစ် လက်မခံနိုင်သောကြောင့် Internal CA သုံးရန် လိုအပ်နိုင်ပါတယ်။

<a name="toc-section-11"></a>

## 9. ရေရှည်အတွက် အကြံပြုချက်

Service များစွာအတွက် Certificate ထုတ်နေရရင် Internal Root CA (လိုအပ်ရင် Intermediate CA ပါဝင်သော PKI) တည်ဆောက်ထားခြင်းက ပိုသင့်တော်ပါသည်။

| Direct Self-Signed | Internal Root CA |
|---|---|
| Service တစ်ခုချင်း Self-Signed Certificate ထုတ်ရသည်။ | CA နဲ့ Service Certificate များ Sign လုပ်နိုင်သည်။ |
| Certificate တစ်ခုချင်း Trust သတ်မှတ်ရသည်။ | Root CA ကို ယုံကြည်အောင် သတ်မှတ်ထားနိုင်သည်။ |
| Certificate အသစ်ပြောင်းလျှင် Client Trust ပြန်ပြင်ရန် လိုနိုင်သည်။ | တူညီသော Trusted CA နဲ့ Sign ထားလျှင် Client Trust ပြန်ပြင်ရန် ပုံမှန်အားနဲ့ မလိုပါဘူး။ |
| Lab, Testing, Service အနည်းငယ်အတွက် သင့်တော်သည်။ | Enterprise Internal Infrastructure အတွက် ပိုသင့်တော်သည်။ |

Certificate ထုတ်ထားခြင်းသာ ဖြစ်ပြီး HTTPS Service၊ Client Trust နဲ့ Domain Resolution တို့ကို လိုအပ်သလို နောက်ပိုင်း သီးခြား Configure လုပ်ရပါမယ်။

---

**နောက်ထပ် Service တစ်ခုအတွက် Certificate ထုတ်လိုရင် Step 3 မှ ပြန်စပါ။** OpenSSL ကို အကြိမ်တိုင်း Install လုပ်ရန် မလိုပါဘူး။

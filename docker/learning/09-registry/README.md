[← Phase 08](../08-multi-container/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 10](../10-security/README.md) →

# Phase 09 · Private Docker Registry

TLS နဲ့ login ဝင်ပြီး image push၊ pull နဲ့ digest စစ်နိုင်မယ်။

## ကိုယ်ပိုင် Registry ဘာကြောင့်လိုလဲ

Build agent က ဆောက်ထားတဲ့ image ကို UAT မှာ တင်ပြီး စစ်မယ်။ အောင်သွားတဲ့ image တစ်ခုတည်းကို production ဆီ ဆက်ပို့ချင်တယ်။ အဲဒီအခါ tag၊ digest နဲ့ read/write permission တွေ လိုလာတယ်။

```mermaid
flowchart LR
    B["Build"] -->|"push"| R["TLS Registry"]
    R -->|"pull digest"| U["UAT"]
    U --> V{"စစ်ပြီးပြီလား"}
    V -->|Yes| P["Production"]
    R -->|"same digest"| P
```

## Lab A · Ubuntu Engine VM တစ်လုံးထဲမှာ TLS နဲ့ စမ်းမယ်

သီးသန့် Linux lab VM သုံးပါ။ [prepare.sh](prepare.sh) က ဒေသတွင်း CA တစ်ခု၊ localhost အတွက် ၃၀ ရက်ခံ certificate နဲ့ bcrypt password file ထုတ်မယ်။ CA key ကို registry container ထဲ mount မလုပ်ပါဘူး။ [compose.yaml](compose.yaml) က loopback မှာပဲ port ဖွင့်တယ်။ Ubuntu မှာ `apache2-utils` က `htpasswd` ပေးတယ်။

```bash
cd "$LEARN/09-registry"
sudo apt install -y apache2-utils openssl
bash prepare.sh
docker compose up -d
docker compose logs --tail 15
curl --cacert .local/ca.crt -i https://localhost:15000/v2/
curl --cacert .local/ca.crt -u learner -i https://localhost:15000/v2/
```

`prepare.sh` က ပထမအကြိမ်ပဲ run ပါ။ `.local` ရှိနေရင် မူရင်း key ကို မရေးမိဖို့ ရပ်မယ်။ Password ကို prompt မှာ ထည့်ပါ။ ပထမ curl မှာ 401 ရပြီး နောက်တစ်ခါ 200 ပြန်လာရမယ်။ 401 ရတာ TLS handshake ပြီးလို့ HTTP အထိ ရောက်တယ်ဆိုတဲ့ သက်သေတစ်ခုပါ။

### Docker daemon က CA ကို ယုံကြည်အောင် ပြင်မယ်

Linux Engine အတွက် registry အလိုက် သီးခြား directory သုံးပါ။ ရှိပြီးသား CA ကို အစားမထိုးပါနဲ့။ Client VM တခြားတစ်လုံး သုံးရင် `localhost` က အဲဒီ client ကိုပဲ ညွှန်းမယ်။

```bash
TRUST=/etc/docker/certs.d/localhost:15000
sudo install -d -m 0755 "$TRUST"
sudo test -e "$TRUST/dlearn.crt" || sudo install -m 0644 .local/ca.crt "$TRUST/dlearn.crt"
sudo cmp .local/ca.crt "$TRUST/dlearn.crt"
docker login localhost:15000 --username learner
```

`cmp` မတူရင် ရပ်ပြီး အရင် Lab CA ဟုတ်မဟုတ် စစ်ပါ။ `x509` ဖြစ်ရင် hostname၊ port ပါတဲ့ directory အမည်နဲ့ certificate သက်တမ်း စစ်ပါ။ Lab VM မှာ engine restart လိုရင် အရင်ဆုံး running workload တွေ စစ်ပါ။ Credential helper မသတ်မှတ်ထားရင် Docker config ထဲမှာ login အချက်အလက် ကျန်နိုင်တယ်။

## Lab B · Tag ကနေ digest ထိ

```bash
docker build -t dlearn-node:v1 "$LEARN/06-dockerfile/app"
REF=localhost:15000/lab/node:v1
docker tag dlearn-node:v1 "$REF"
docker push "$REF"
docker pull "$REF"
docker image inspect "$REF" --format '{{json .RepoDigests}}' | jq
PIN=$(docker image inspect "$REF" --format '{{json .RepoDigests}}' |
  jq -er '.[] | select(startswith("localhost:15000/lab/node@sha256:"))' | head -n 1)
docker pull "$PIN"
docker run --rm "$PIN" node --version
docker logout localhost:15000
```

Push output က digest နဲ့ `PIN` ကို တိုက်စစ်ပါ။ Digest က ဘယ် content လဲဆိုတာ ခွဲပေးတယ်။ ဘယ်သူ build ခဲ့လဲ သိဖို့ signature နဲ့ provenance ကို သီးခြားစစ်ရမယ်။

## လေ့ကျင့်ခန်း

TLS error၊ 401 နဲ့ `manifest unknown` ကို ဘယ်အစဉ်နဲ့ စစ်မလဲ။

<details><summary>အဖြေကြည့်ရန်</summary>

ပထမဆုံး server name၊ certificate chain၊ clock ကို စစ်ပါ။ HTTP ပြန်လာရင် login နဲ့ permission စစ်ပါ။ နောက်ဆုံး repository path၊ tag နဲ့ digest ကို စစ်ပါ။ `insecure-registries` နဲ့ TLS စစ်ဆေးမှုကို ကျော်စရာမလိုပါဘူး။

</details>

## Production အတွက်

ဒီ Basic Auth Lab က account အလိုက် repository permission မခွဲထားဘူး။ အပြင်မှာ သုံးမယ်ဆိုရင် သီးခြား FQDN၊ trusted TLS၊ build agent အတွက် push၊ deploy agent အတွက် pull-only၊ immutable tag၊ retention၊ storage backup နဲ့ audit log ပြင်ပါ။ Phase 12 မှာ ဒီ registry ကို ဆက်သုံးမယ်။ ခဏရပ်ချင်ရင် `docker compose stop` သုံးပါ။

## ဆက်ဖတ်ရန်

[Distribution](https://distribution.github.io/distribution/about/deploying/) · [Registry trust](https://docs.docker.com/engine/security/certificates/)

---

[← Phase 08](../08-multi-container/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 10](../10-security/README.md) →

[← Phase 11](../11-monitoring/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 13](../13-recovery/README.md) →

# Phase 12 · CI/CD with Jenkins

Test အောင်တဲ့ build ကို registry ပို့ပြီး deploy လုပ်မယ့် digest ထုတ်နိုင်မယ်။

## Git commit တစ်ခုက ဘယ် image အထိ ရောက်သွားလဲ

```mermaid
flowchart TD
    G["Trusted Git commit"] --> C["Clean agent"]
    C --> B["Build + unit tests"]
    B --> I["HTTP + DB + restore tests"]
    I --> Q{"Tests passed?"}
    Q -->|No| F["Stop and inspect"]
    Q -->|Yes| M{"Approved main?"}
    M -->|Yes| R["Push API and Web"]
    M -->|No| N["Test only"]
    R --> D["Archive release.env"]
    D --> U["UAT verification"]
    U --> P["Approved deployment"]
```

CI က image ဆောက်ပြီး စစ်တယ်။ CD အတွက် release တစ်ခုကို UAT ထိပို့ပြီး စစ်ဆေးနိုင်ဖို့ commit ID နဲ့ image digest နှစ်ခု သိမ်းမယ်။ ဒီ pipeline က production ကို အလိုအလျောက် မပြောင်းပါဘူး။

## Lab A · Test pipeline ကို အရင်ဖတ်ပါ

[API test](../project/api/handler.test.mjs) က database မလိုဘဲ 201၊ 404၊ 503၊ metrics နဲ့ error response ကို စစ်တယ်။ Node.js 24 ရှိရင် `node --test api/handler.test.mjs` သုံးပါ။ မရှိရင် Docker နဲ့ စမ်းနိုင်တယ်။

```bash
cd "$LEARN/project"
bash prepare.sh
docker run --rm --mount "type=bind,src=$PWD/api,dst=/src,readonly" \
  -w /src node:24-bookworm-slim node --test handler.test.mjs
git status --short -- api/package-lock.json web/package-lock.json
git check-ignore .local/db_admin
```

ပထမဆုံး resolve လုပ်ရင် ထွက်လာတဲ့ lockfile နှစ်ခုကို dependency review လုပ်ပါ။ မိမိပိုင် training branch မှာ source နဲ့အတူ commit လုပ်ပြီးမှ Jenkins checkout လုပ်ပါ။ `git add .` နဲ့ secret တွေ အကုန်မပါဖို့ သက်ဆိုင်တဲ့ ဖိုင်နှစ်ခုပဲ ရွေးပါ။ CI က lockfile မရှိရင် ရပ်မယ်။ Build အတွင်း `npm ci` နဲ့ lockfile ထဲက version တွေကို သုံးတယ်။ Base image digest တွေပါ ပုံသေသတ်မှတ်မှ နောက်တစ်ကြိမ် ပြန်ဆောက်တဲ့အခါ ပိုတူနိုင်မယ်။

## Lab B · Jenkins မှာ ချိတ်မယ်

1. သီးသန့် စွန့်ပစ်နိုင်တဲ့ Linux agent တစ်လုံးမှာ Git၊ Docker Engine၊ Compose၊ Bash၊ curl၊ jq နဲ့ OpenSSL ပြင်ပါ။ Label ကို `trusted-docker-lab` ပေးပါ။ Job တစ်ခုလျှင် workspace အသစ်သုံးပါ။ တခြား production workload တွေနဲ့ Docker daemon မမျှသုံးပါနဲ့။
2. [Phase 09](../09-registry/README.md) registry ကို agent နဲ့ daemon တူတဲ့ VM မှာ သုံးရင် `localhost:15000` အတိုင်းထားနိုင်တယ်။ Registry သီးခြားဆိုရင် Jenkinsfile ထဲက `REGISTRY` ကို TLS certificate နဲ့ကိုက်တဲ့ DNS နဲ့ port ပြောင်းပြီး agent မှာ CA trust စစ်ပါ။
3. Jenkins မှာ Pipeline၊ Git၊ Credentials Binding နဲ့ သက်ဆိုင်ရာ branch source plugin ပြင်ပါ။ Folder-level Username with password credential ID ကို `lab-registry` ပေးပါ။ Agent က registry ကို push လုပ်နိုင်မှသာ ထည့်ပါ။
4. Multibranch Pipeline ဖန်တီးပြီး review ပြီးသား training repo ကို ချိတ်ပါ။ Script Path ကို `docker/learning/project/Jenkinsfile` ထားပါ။ Fork PR နဲ့ မယုံကြည်ရတဲ့ branch ကို ဒီ privileged agent မှာ မဆောက်ပါနဲ့။ `when` တစ်ခုတည်းက credential access ကို မကာကွယ်နိုင်ပါဘူး။
5. Scan လုပ်ပြီး trusted main build ကို run ပါ။ [Jenkinsfile](../project/Jenkinsfile) → [ci.sh](../project/ci.sh) → [publish.sh](../project/publish.sh) အစဉ်နဲ့ Console ကို တိုက်စစ်ပါ။

| Stage | စစ်ဆေးချက် | Fail ဖြစ်ရင် |
| --- | --- | --- |
| Checkout | Commit SHA နဲ့ build number | Checkout ref နဲ့ script path စစ်ပါ |
| Build | Node test၊ Next.js static export | ပထမဆုံး fail တဲ့ layer၊ lockfile နဲ့ network စစ်ပါ |
| Integration | သီးသန့် project၊ port 18089၊ ticket ID 1၊ backup နဲ့ restore | Stale volume သို့မဟုတ် agent ပြိုင်သုံးတာ စစ်ပါ |
| Publish | API/Web digest နှစ်ခုပါတဲ့ `release.env` | Login၊ repository permission၊ digest ထွက်မထွက် စစ်ပါ |

`ci.sh` က `dlearnci` နောက်က နံပါတ်ပါတဲ့ project အသစ်ကိုပဲ လက်ခံတယ်။ Test volume တွေကို အဆုံးမှာ ရှင်းတယ်။ လက်ရှိ `project/.local` ရှိတဲ့ နေ့စဉ် Lab ထဲမှာ မသုံးပါနဲ့။ Registry login အတွက် ယာယီ Docker config သုံးပြီး password ကို stdin ကနေ ထည့်တယ်။

## လေ့ကျင့်ခန်း

ကိုယ့်သီးသန့် test branch မှာ 201 စစ်တဲ့ assertion ကို 200 လို့ တမင်ပြောင်းပါ။ Publish အဆင့်ရောက်မရောက် ကြည့်ပါ။ ပြီးရင် assertion ပြန်ပြင်ပါ။

<details><summary>အဖြေကြည့်ရန်</summary>

`npm test` မှာ assertion fail ဖြစ်ပြီး build ရပ်ရမယ်။ အဲဒီ build က image အသစ်နဲ့ release artifact မထုတ်ရဘူး။ အောင်တဲ့ main build ရဲ့ artifact မှာ `RELEASE`၊ `API_IMAGE`၊ `WEB_IMAGE` သုံးကြောင်းသာ ပါမယ်။ Digest နဲ့ Jenkins build record ကို တိုက်ပြီးမှ [Phase 15](../15-production/README.md) မှာ သုံးပါ။

</details>

## ဆက်ဖတ်ရန်

[Jenkinsfile](https://www.jenkins.io/doc/book/pipeline/jenkinsfile/) · [Credentials](https://www.jenkins.io/doc/pipeline/steps/credentials-binding/)

---

[← Phase 11](../11-monitoring/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 13](../13-recovery/README.md) →

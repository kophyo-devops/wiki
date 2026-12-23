[← Phase 04](../04-networking/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 06](../06-dockerfile/README.md) →

# Phase 05 · Volume & Data Persistence

Container အသစ်ဆောက်ပြီး မူရင်း data ပြန်ဖတ်နိုင်မယ်။

## Container ပြန်ဆောက်ရင် ဘာတွေကျန်မလဲ

| သိမ်းတဲ့နေရာ | ဘယ်သူစီမံလဲ | Container ဖယ်ပြီးရင် |
| --- | --- | --- |
| Writable layer | Container တစ်ခုချင်း | အဲဒီ layer ထဲက file ပျောက်မယ် |
| Named volume | Docker | Volume ကို သီးခြားမဖယ်သရွေ့ ပြန်ချိတ်လို့ရတယ် |
| Bind mount | Host filesystem | Host ဖိုင် ဆက်ရှိတယ် |
| tmpfs | Memory | Container ရပ်လိုက်ရင် အကြောင်းအရာ ပျောက်မယ် |

## Lab A · ဖိုင်နှစ်ခုရေးပြီး တစ်ခုပဲ ပြန်ဖတ်ရအောင် စမ်းမယ်

`docker volume ls` မှာ `dlearn05-notes` ရှိပြီးသားဆို ကိုယ့် Lab ဟုတ်မဟုတ် အရင်စစ်ပါ။ `--rm` သုံးထားလို့ command ပြီးတာနဲ့ ပထမ container ကို ဖယ်ပေးမယ်။

```bash
docker volume create dlearn05-notes
docker run --rm --mount type=volume,src=dlearn05-notes,dst=/notes \
  busybox:1.37 sh -c 'echo 101 > /notes/id; echo temp > /tmp/id; cat /notes/id /tmp/id'
docker run --rm --mount type=volume,src=dlearn05-notes,dst=/notes,readonly \
  busybox:1.37 sh -c 'cat /notes/id; test ! -e /tmp/id && echo "local file gone"'
docker volume inspect dlearn05-notes
```

ပထမအကြိမ် `101` နဲ့ `temp` ထွက်မယ်။ ဒုတိယအကြိမ် `101` နဲ့ `local file gone` ရရမယ်။ Volume တစ်ခုကို container အသစ်နဲ့ ချိတ်တာပါ။ Docker Desktop ရဲ့ volume mountpoint ကို Windows path လို သွားမပြင်ပါနဲ့။

## Lab B · Host က HTML ပြင်မယ်

```bash
LAB_HTML=$(mktemp -d)
chmod 755 "$LAB_HTML"
printf '%s\n' 'Helpdesk v1' > "$LAB_HTML/index.html"
chmod 644 "$LAB_HTML/index.html"
docker run -d --name dlearn-html -p 127.0.0.1:18085:80 \
  --mount "type=bind,src=$LAB_HTML,dst=/usr/share/nginx/html,readonly" nginx:alpine
curl -fsS http://127.0.0.1:18085
printf '%s\n' 'Helpdesk v2' > "$LAB_HTML/index.html"
curl -fsS http://127.0.0.1:18085
docker inspect --format '{{json .Mounts}}' dlearn-html | jq
```

Container မပြောင်းဘဲ `v2` မြင်ရမယ်။ `RW: false` ဆိုတာ container ကနေ ရေးခွင့်မရှိတာ။ Host ဘက်ကတော့ ရေးလို့ရတယ်။ Empty directory ကို NGINX root မှာ mount လုပ်ရင် image ထဲက မူရင်းဖိုင်တွေကို ဖုံးသွားလို့ 403 ဖြစ်နိုင်တယ်။

## လေ့ကျင့်ခန်း

`dlearn05-notes` မှာ data ရှိနေရင် disk ပျက်သွားလည်း စိတ်ချရပြီလား။ ဖိုင်ကို သီးခြား volume ဆီ ပြန်ယူကြည့်ပါ။

<details><summary>စမ်းသပ်နည်းကြည့်ရန်</summary>

```bash
set -o pipefail
docker volume create dlearn05-copy
docker run --rm -v dlearn05-notes:/src:ro busybox:1.37 tar -C /src -cf - . |
  docker run --rm -i -v dlearn05-copy:/dest busybox:1.37 tar -C /dest -xf -
docker run --rm -v dlearn05-copy:/data:ro busybox:1.37 cat /data/id
```

`101` ပြန်ရပေမယ့် volume နှစ်ခုလုံး disk တစ်ခုတည်းမှာ ရှိနေသေးတယ်။ Off-host copy နဲ့ restore စမ်းသပ်ချက် လိုတယ်။ Running PostgreSQL data directory ကို ဒီနည်းနဲ့ tar လုပ်ရင် consistency အာမခံမရလို့ [Phase 13](../13-recovery/README.md) က database backup နည်းကို သုံးပါ။

</details>

## Lab ရှင်းရန်

`docker rm` လုပ်ပြီးမှ HTML ဖိုင် ရှိနေသေးတာကို ကြည့်ပါ။ အောက်ဆုံး volume command ကို lab data မလိုတော့မှသာ သုံးပါ။ လေ့ကျင့်ခန်းမလုပ်ထားရင် `dlearn05-copy` ကို ချန်ပါ။

```bash
docker stop dlearn-html
docker rm dlearn-html
cat "$LAB_HTML/index.html"
docker volume rm dlearn05-notes dlearn05-copy
```

## ဆက်ဖတ်ရန်

[Volumes](https://docs.docker.com/engine/storage/volumes/) · [Bind mounts](https://docs.docker.com/engine/storage/bind-mounts/)

---

[← Phase 04](../04-networking/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 06](../06-dockerfile/README.md) →

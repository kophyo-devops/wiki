[← Phase 02](../02-installation/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 04](../04-networking/README.md) →

# Phase 03 · Image & Container Management

Container ရပ်သွားရတဲ့အကြောင်းကို logs နဲ့ exit code ကနေ ရှာနိုင်မယ်။

## Image ကို နာမည်ပြောင်းရင် နေရာ နှစ်ဆယူသလား

[Phase 01](../01-fundamentals/README.md) က `web-a` နဲ့ `web-b` ကို ဆက်သုံးမယ်။ `nginx` က repository၊ `alpine` က tag ပါ။ Tag ကို တခြား build ဆီ ပြန်ညွှန်းလို့ရတယ်။ Registry ထဲက ထုတ်ထားတဲ့ content အတိအကျကို ညွှန်းချင်ရင် digest ကို သုံးပါ။

```sh
docker image tag nginx:alpine dlearn-nginx:first
docker image ls nginx
docker image ls dlearn-nginx
docker image inspect nginx:alpine --format '{{json .RepoDigests}}'
docker system df
```

IMAGE ID တူနေမယ်။ Tag အသစ်က လက်ရှိ image ဆီကိုပဲ ညွှန်းတယ်။ Local image ID နဲ့ registry manifest digest က မတူနိုင်တယ်။

## Lab A · Running container ကို ကြည့်မယ်

```sh
docker top web-a
docker exec web-a nginx -t
docker inspect --format '{{json .NetworkSettings.Ports}}' web-a
docker stats --no-stream web-a web-b
docker logs --since 10m --tail 20 web-a
```

`exec` က running container အတွင်းက command တစ်ခု ထပ်စတယ်။ `nginx -t` က config syntax စစ်ပေးတယ်။ Traffic ရောက်မရောက်ကို browser ကနေ request တစ်ခုပို့ပြီး log ထပ်ကြည့်ပါ။

## Lab B · NGINX စပြီး ချက်ချင်းရပ်သွားတယ်

အောက်မှာ config file အမည်ကို တမင်မှားထားတယ်။ Container ID ထွက်ပြီး ခဏကြာမှ စစ်ပါ။

```sh
docker run -d --name dlearn-fail nginx:alpine nginx -c /tmp/no-such.conf -g 'daemon off;'
docker ps -a --filter name=dlearn-fail
docker inspect --format '{{.State.Status}} / {{.State.ExitCode}} / OOM={{.State.OOMKilled}}' dlearn-fail
docker logs dlearn-fail
```

`Exited`၊ သုညမဟုတ်တဲ့ exit code နဲ့ ဖိုင်မတွေ့တဲ့ error ပေါ်မယ်။ အဓိက process ပြီးသွားလို့ container ရပ်တယ်။ `docker start` ပြန်လုပ်ရင် command အမှားက ရှိနေသေးတယ်။ အရင်းခံ command ကို ပြင်ပြီး ပြန်ဆောက်ပါ။

```sh
docker rm dlearn-fail
docker run -d --name dlearn-fail nginx:alpine
docker exec dlearn-fail nginx -t
docker stop dlearn-fail
docker rm dlearn-fail
```

| တွေ့ရတာ | နောက်ထပ်စစ်ရန် |
| --- | --- |
| Exit 0 | တစ်ခါတည်းလုပ်တဲ့ job ပြီးသလား၊ ပုံမှန် stop ခဲ့သလား |
| Exit 137 | SIGKILL ဖြစ်နိုင်လို့ `OOMKilled` နဲ့ host kernel log ကို တွဲစစ်ပါ |
| Restarting | `docker inspect --format '{{.RestartCount}}' NAME` နဲ့ log အစပိုင်းကို ပြန်ကြည့်ပါ |
| Running ဖြစ်ပေမယ့် HTTP မရ | Process တက်နေတာ၊ app အသင့်ဖြစ်တာနဲ့ port ချိတ်ထားတာကို ခွဲစစ်ပါ |

## လေ့ကျင့်ခန်း

`web-a` ရဲ့ default page ကို စမ်းပြင်မယ်။ Stop/start လုပ်ရင် ပြောင်းထားတာ ကျန်သေးလား။

```sh
docker exec web-a sh -c 'echo Lab-A > /usr/share/nginx/html/index.html'
docker diff web-a
docker restart web-a
docker exec web-a cat /usr/share/nginx/html/index.html
docker exec web-b head -n 2 /usr/share/nginx/html/index.html
```

<details><summary>အဖြေကြည့်ရန်</summary>

`web-a` မှာ `Lab-A` ကျန်တယ်။ `web-b` က default page ပါပဲ။ ကိုယ်ပြင်ထားတာ `web-a` ရဲ့ writable layer ထဲမှာပဲ ရှိတယ်။ Container ဖယ်ရင် ပျောက်မယ်။ ပြန်သုံးရမယ့် config ကို Dockerfile ဒါမှမဟုတ် mount ထဲမှာ သိမ်းပါ။

</details>

## Lab ရှင်းရန်

Phase 01 မှာ ကိုယ်တိုင် ဆောက်ထားတဲ့ နှစ်ခုကိုသာ ရှင်းပါ။ အောက်က `image rm` က lab tag ကိုပဲ ဖယ်တယ်။

```sh
docker stop web-a web-b
docker rm web-a web-b
docker image rm dlearn-nginx:first
```

## ဆက်ဖတ်ရန်

[Run](https://docs.docker.com/reference/cli/docker/container/run/) · [Inspect](https://docs.docker.com/reference/cli/docker/inspect/)

---

[← Phase 02](../02-installation/README.md) · [သင်ခန်းစာအားလုံး](../README.md) · [Phase 04](../04-networking/README.md) →

# Docker Desktop ကို Windows မှာ Install လုပ်နည်း (WSL 2)

> **Target:** Supported Windows 11 workstation (x64 / ARM64)  
> **Backend:** WSL 2 — Linux containers  
> **Documentation reviewed:** 17 December 2026

Windows မှာ Docker သုံးဖို့ Docker Desktop နဲ့ WSL 2 ကို အသုံးပြုထားပါတယ်။ Web application development၊ database၊ CI/CD lab နဲ့ container testing တွေအတွက် သင့်တော်ပါတယ်။ Docker Engine၊ CLI၊ Buildx နဲ့ Compose plugin ပါပြီးသားဖြစ်လို့ သီးသန့် install ထပ်လုပ်ဖို့ မလိုပါဘူး။ Production Linux server အတွက်တော့ [Ubuntu installation guide](../ubuntu/README.md) ကို သုံးပါ။

## 1. System Requirements

- Docker Desktop က လက်ရှိ support လုပ်ထားတဲ့ 64-bit Windows release နဲ့ edition
- Hardware virtualization (Intel VT-x / AMD-V) နဲ့ SLAT support
- RAM အနည်းဆုံး 8 GB၊ development lab အတွက် 16 GB သို့မဟုတ် ပိုများတာ အဆင်ပြေပါတယ်။
- WSL version 2.1.5 နှင့်အထက် (လက်ရှိ Docker requirements ကို ပြန်စစ်ပါ။)
- Internet access၊ လုံလောက်တဲ့ disk space နဲ့ လိုအပ်ရင် administrator access

Windows 11 ကို ဦးစားပေးထားပါတယ်။ Windows 10 သုံးနေသေးရင် Microsoft servicing status နဲ့ [Docker Desktop system requirements](https://docs.docker.com/desktop/setup/install/windows-install/#system-requirements) ကို အရင်စစ်ပါ။ WSL install လုပ်လို့ရတာနဲ့ Docker Desktop support ရတယ်လို့ မဆိုလိုပါဘူး။ Docker Desktop ကို Windows Server production OS အတွက် မသုံးပါနဲ့။

## 2. Check Windows & Virtualization

PowerShell ဖွင့်ပြီး Windows version နဲ့ CPU architecture ကို စစ်ပါ။

```powershell
winver
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber, OSArchitecture
```

Task Manager > Performance > CPU မှာ `Virtualization: Enabled` ဖြစ်မဖြစ် ကြည့်ပါ။ Disabled ဖြစ်နေရင် BIOS/UEFI ထဲက virtualization setting ကို enable လုပ်ဖို့ လိုပါတယ်။ Company laptop ဆိုရင် IT policy နဲ့ ကိုက်ညီမှ ပြောင်းပါ။

## 3. Install and Update WSL 2

WSL မရှိသေးရင် PowerShell ကို **Run as administrator** နဲ့ ဖွင့်ပြီး အောက်က command ကို run ပါ။

```powershell
wsl --install --no-distribution
```

Restart တောင်းရင် restart လုပ်ပါ။ WSL ရှိပြီးသားဆို install command ကို ကျော်နိုင်ပါတယ်။ PowerShell ပြန်ဖွင့်ပြီး WSL ကို update လုပ်ပါ။

```powershell
wsl --update
wsl --set-default-version 2
wsl --version
wsl --status
```

Docker Desktop ကို PowerShell ကနေ သုံးဖို့ Ubuntu distribution သီးသန့် install လုပ်ထားစရာ မလိုပါဘူး။ Linux shell ထဲကနေ development လုပ်ချင်ရင် အောက်က optional step ကို ဆက်လုပ်ပါ။

```powershell
wsl --list --online
wsl --install -d Ubuntu-24.04
wsl -l -v
```

Ubuntu ရဲ့ ပထမဆုံး launch မှာ Linux username နဲ့ password သတ်မှတ်ပါ။ Distribution နာမည်ကို online list ထဲကအတိုင်း သုံးပါ။ Version 1 ဖြစ်နေရင် လက်ရှိ distribution နာမည်ကို `wsl -l -v` နဲ့ ကြည့်ပြီး `wsl --set-version Ubuntu-24.04 2` သုံးနိုင်ပါတယ်။

## 4. Install Docker Desktop

[Official Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/) ကနေ CPU architecture နဲ့ ကိုက်တဲ့ installer ကို download လုပ်ပါ။

1. `Docker Desktop Installer.exe` ကို ဖွင့်ပါ။
2. Installation mode ရွေးခိုင်းရင် ကိုယ့် account တစ်ခုတည်းသုံးဖို့ per-user mode ကို ရွေးပါ။ Organization policy ရှိရင် သတ်မှတ်ထားတဲ့ mode ကို သုံးပါ။
3. Backend ရွေးခိုင်းရင် WSL 2 ကို ရွေးပြီး installation ဆက်လုပ်ပါ။
4. Installation ပြီးရင် Start Menu ကနေ Docker Desktop ဖွင့်ပါ။
5. Subscription terms ကို စစ်ပြီး လက်ခံပါ။ Engine အဆင်သင့်ဖြစ်မှ PowerShell ကနေ command တွေ စမ်းပါ။

### Optional — Install with PowerShell

Official installer ကို Downloads folder ထဲ download လုပ်ထားရင် အောက်က command ကို သုံးနိုင်ပါတယ်။ လက်ရှိ installer က per-user mode support လုပ်ကြောင်း official instructions မှာ စစ်ပါ။

```powershell
Set-Location "$HOME\Downloads"
Start-Process '.\Docker Desktop Installer.exe' -Wait -ArgumentList 'install', '--user', '--backend=wsl-2'
```

## 5. Configure WSL 2 Backend

Docker Desktop > Settings > General မှာ `Use the WSL 2 based engine` ကို enable လုပ်ပါ။ Default အနေနဲ့ enable ဖြစ်ပြီးသားဆို setting မပေါ်တာမျိုး ရှိနိုင်ပါတယ်။

Ubuntu WSL ထဲကနေ Docker CLI သုံးချင်ရင် Settings > Resources > WSL Integration မှာ Ubuntu distribution ကို enable လုပ်ပြီး Apply နှိပ်ပါ။ Linux containers mode ကို သုံးပါ။

> Docker Desktop နဲ့ WSL distribution ထဲမှာ သီးသန့် install ထားတဲ့ Docker Engine/CLI နှစ်ခု တပြိုင်တည်း ရှိနေရင် conflict ဖြစ်နိုင်ပါတယ်။ ရှိပြီးသား container data ကို backup လုပ်ပြီးမှ migration သို့မဟုတ် package removal စီစဉ်ပါ။

## 6. Verify Docker Installation

PowerShell အသစ်ဖွင့်ပြီး Docker Client၊ Server နဲ့ Compose ကို စစ်ပါ။

```powershell
docker --version
docker version
docker compose version
docker buildx version
docker context ls
docker info
docker run --rm hello-world
```

`docker version` မှာ Client နဲ့ Server နှစ်ခုစလုံး ပြရပါမယ်။ `Hello from Docker!` ပြလာရင် image pull လုပ်ပြီး container run နိုင်ပြီ ဖြစ်ပါတယ်။

## 7. Test NGINX Container

Local browser ကနေ စမ်းဖို့ NGINX container တစ်ခု run ပါ။ Port ကို loopback မှာပဲ publish လုပ်ထားပါတယ်။

```powershell
docker run -d --name nginx-lab -p 127.0.0.1:8080:80 nginx:alpine
docker ps
curl.exe -I http://localhost:8080
```

Browser မှာ `http://localhost:8080` ဖွင့်ကြည့်ပါ။ NGINX welcome page ပေါ်ရပါမယ်။ စမ်းပြီးရင် ဒီ lab container ကိုပဲ ဖယ်ပါ။

```powershell
docker stop nginx-lab
docker rm nginx-lab
```

## 8. Docker Compose Test

PowerShell မှာ lab folder တစ်ခု ဆောက်ပါ။

```powershell
New-Item -ItemType Directory -Path "$HOME\docker-compose-lab" -Force
Set-Location "$HOME\docker-compose-lab"
notepad compose.yaml
```

`compose.yaml` ထဲမှာ အောက်က configuration ထည့်ပြီး save လုပ်ပါ။

```yaml
services:
  web:
    image: nginx:alpine
    ports:
      - "127.0.0.1:8081:80"
```

```powershell
docker compose config
docker compose up -d
docker compose ps
curl.exe -I http://localhost:8081
docker compose logs --tail 50
```

စမ်းပြီးရင် အဲဒီ folder ထဲမှာပဲ အောက်က command နဲ့ lab ကို ရပ်ပါ။

```powershell
docker compose down
```

## 9. Useful Commands

| Command | Description |
| --- | --- |
| `docker ps` | Running containers |
| `docker ps -a` | All containers |
| `docker images` | Local images |
| `docker logs <container>` | Container logs |
| `docker stats` | Resource usage |
| `docker system df` | Docker disk usage |
| `docker compose ps` | Compose service status |
| `wsl -l -v` | WSL distributions and versions |

## 10. Troubleshooting

| Issue | Check / Resolution |
| --- | --- |
| Docker command not found | Docker Desktop install ပြီးပြီလား စစ်ပြီး PowerShell အသစ်ဖွင့်ပါ။ |
| Cannot connect to Docker daemon | Docker Desktop running ဖြစ်မဖြစ်၊ `docker context ls` နဲ့ active context မှန်မမှန် စစ်ပါ။ |
| WSL update required | `wsl --update` run ပြီး လိုအပ်ရင် restart လုပ်ပါ။ |
| Virtualization error | Task Manager နဲ့ BIOS/UEFI virtualization setting စစ်ပါ။ VM ဖြစ်ရင် nested virtualization support လိုပါတယ်။ |
| Port already in use | `Get-NetTCPConnection -LocalPort 8080` နဲ့ စစ်ပြီး free port ပြောင်းသုံးပါ။ |
| Image pull error | Internet၊ DNS၊ proxy၊ registry access နဲ့ certificate trust ကို စစ်ပါ။ |
| Ubuntu မှာ Docker CLI မရ | WSL version 2 ဖြစ်မဖြစ်နဲ့ Docker Desktop WSL Integration ကို စစ်ပါ။ |

WSL backend ရပ်နေတယ်ဆိုရင် Docker Desktop ကို Quit လုပ်ပြီးမှ အောက်က command ကို သုံးနိုင်ပါတယ်။

```powershell
wsl --shutdown
```

ဒီ command က WSL distribution အားလုံးနဲ့ အဲဒီထဲက running process တွေကို ရပ်လိုက်မှာပါ။ အလုပ်လုပ်နေတဲ့ service ရှိရင် အရင် save/stop လုပ်ထားပါ။ ပြီးရင် Docker Desktop ပြန်ဖွင့်ပါ။ မဖြေရှင်းနိုင်သေးရင် Docker Desktop ရဲ့ Troubleshoot menu မှာ diagnostics စစ်ပါ။ Factory reset ကို backup မရှိဘဲ မလုပ်ပါနဲ့။

## 11. Operational & Security Notes

- Development source code ကို WSL Linux filesystem ထဲမှာထားပြီး WSL terminal ကနေ build လုပ်ရင် Linux-heavy project တွေအတွက် file I/O ပိုအဆင်ပြေနိုင်ပါတယ်။
- Container ports ကို လိုအပ်သလောက်ပဲ publish လုပ်ပါ။ Local-only service အတွက် `127.0.0.1` binding သုံးပါ။
- `.env`၊ API token၊ private key နဲ့ production credentials တွေကို Git ထဲ မတင်ပါနဲ့။
- Image၊ container နဲ့ volume တွေရဲ့ disk usage ကို `docker system df` နဲ့ ပုံမှန်စစ်ပါ။ Volume data backup မရှိဘဲ prune/reset မလုပ်ပါနဲ့။
- Company laptop မှာ Docker Desktop သုံးရင် license၊ security policy နဲ့ approved version ကို စစ်ပါ။ ဝန်ထမ်း 250 ထက်များတာ သို့မဟုတ် နှစ်စဉ်ဝင်ငွေ USD 10 million ထက်များတဲ့ enterprise မှာ commercial use အတွက် paid subscription လိုပါတယ်။ လက်ရှိ [subscription terms](https://www.docker.com/legal/docker-subscription-service-agreement/) ကို အတည်ပြုပါ။

## 12. Installation Checklist

- [ ] Windows version and architecture checked
- [ ] Hardware virtualization enabled
- [ ] WSL 2 installed and updated
- [ ] Docker Desktop installed and engine running
- [ ] Docker CLI, Compose and Buildx verified
- [ ] hello-world test passed
- [ ] NGINX and Compose lab tested
- [ ] Firewall, storage and licensing reviewed

## References

- [Docker Desktop installation on Windows](https://docs.docker.com/desktop/setup/install/windows-install/)
- [Docker Desktop WSL 2 backend](https://docs.docker.com/desktop/features/wsl/)
- [Microsoft — Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install)
- [Microsoft — Basic WSL commands](https://learn.microsoft.com/en-us/windows/wsl/basic-commands)
- [Docker Desktop troubleshooting](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/topics/)
- [Docker Compose](https://docs.docker.com/compose/)

---

ဒီ guide က installation နဲ့ local lab verification အတွက် ရေးထားတာပါ။ Host တစ်ခုချင်းစီမှာ အထက်က checklist အတိုင်း စစ်ဆေးပြီးမှ အဆင်သင့်ဖြစ်ကြောင်း သတ်မှတ်ပါ။

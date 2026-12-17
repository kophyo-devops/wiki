# Node.js v24.14.1 ကို Windows မှာ Install လုပ်နည်း

> **Target:** Windows 11 x64 (supported release)  
> **Method:** Official MSI installer

Windows မှာ Node.js ကို official MSI installer နဲ့ တင်တာ အလွယ်ဆုံးပါ။ node၊ npm၊ npx နဲ့ PATH ကို installer က စီမံပေးပါတယ်။ Windows 10 သုံးနေရင် OS vendor support / ESU အခြေအနေကို အရင်စစ်ပါ။ Node.js က EOL OS ကို supported platform အနေနဲ့ မသတ်မှတ်ပါဘူး။ ARM64 စက်ဆို arm64 MSI ကို သီးသန့်ရွေးပါ။

v24.14.1 က ဒီ guide အတွက် သတ်မှတ်ထားတဲ့ version ပါ။ Production နဲ့ company workstation အတွက် supported security patch ကို ပြန်စစ်ပါ။

## 1. Existing Installation စစ်ပါ

```powershell
winver
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture
Get-Command node,npm,npx -All -ErrorAction SilentlyContinue
where.exe node
```

Node.js ရှိပြီးသားဆို nvm-windows၊ MSI၊ winget ဘယ်နည်းနဲ့ install ထားလဲ စစ်ပါ။ Version manager နဲ့ MSI ကို မရောသုံးတာ ပိုကောင်းပါတယ်။

## 2. Official MSI Download

- [Windows x64 MSI — v24.14.1](https://nodejs.org/dist/v24.14.1/node-v24.14.1-x64.msi)
- [Windows ARM64 MSI — v24.14.1](https://nodejs.org/dist/v24.14.1/node-v24.14.1-arm64.msi)

Browser ကနေ download လုပ်လို့ရသလို PowerShell နဲ့လည်း ဆွဲလို့ရပါတယ်။ အောက်က block က x64 အတွက်ပါ။ Download ပြီးရင် official release page မှာပါတဲ့ SHA-256 နဲ့ တိုက်စစ်ထားပါတယ်။

```powershell
$ErrorActionPreference = "Stop"
$work = Join-Path $HOME "Downloads"
New-Item -ItemType Directory -Path $work -Force | Out-Null
$msi = Join-Path $work "node-v24.14.1-x64.msi"
Invoke-WebRequest -Uri "https://nodejs.org/dist/v24.14.1/node-v24.14.1-x64.msi" -OutFile $msi
$expected = "fd8ba3e8262738959cad50e6f6e71d689eab7dd09fc7231b51d78abe7852d4ec"
$actual = (Get-FileHash -Path $msi -Algorithm SHA256).Hash
if ($actual -ne $expected) { throw "SHA-256 mismatch. Do not install." }
Get-AuthenticodeSignature -FilePath $msi | Format-List Status, StatusMessage, SignerCertificate
if ((Get-AuthenticodeSignature -FilePath $msi).Status -ne "Valid") { throw "Signature verification failed." }
Write-Host "Installer verified: $msi"
```

Signature valid ဖြစ်ပြီး publisher ကိုလည်း စစ်ပြီးမှ install လုပ်ပါ။ ARM64 သုံးရင် URL၊ filename နဲ့ checksum သုံးခုလုံး သက်ဆိုင်ရာ release အတိုင်း လဲပါ။

## 3. Install Node.js

MSI ကို double click လုပ်ပြီး Next နှိပ်ပါ။ License terms ကို ဖတ်ပြီး install location ကို ပုံမှန် `C:\Program Files\nodejs\` ထားလို့ရပါတယ်။ npm package manager နဲ့ Add to PATH feature ကို enable ထားပါ။ Native module build tools ထပ်သွင်းဖို့ မေးရင် လိုမှ ရွေးပါ။ Company စက်ဆို administrator permission နဲ့ software policy ကို လိုက်နာပါ။

PowerShell နဲ့ GUI installer ဖွင့်ချင်ရင် အပေါ်က verify လုပ်ထားတဲ့ session ထဲမှာ run ပါ။

```powershell
if ((Get-FileHash -Path $msi -Algorithm SHA256).Hash -ne $expected) { throw "SHA-256 mismatch" }
if ((Get-AuthenticodeSignature -FilePath $msi).Status -ne "Valid") { throw "Invalid signature" }
$p = Start-Process msiexec.exe -ArgumentList "/i `"$msi`"" -Verb RunAs -Wait -PassThru
if ($p.ExitCode -notin 0,3010) { throw "MSI failed: $($p.ExitCode)" }
if ($p.ExitCode -eq 3010) { Write-Host "Restart required." }
```

## 4. Version နဲ့ PATH စစ်ပါ

PowerShell သို့မဟုတ် Windows Terminal အဟောင်းကို ပိတ်ပြီး အသစ်ဖွင့်ပါ။

```powershell
node -v
npm.cmd -v
npx.cmd -v
where.exe node
Get-Command node -All
node -p 'process.execPath'
node -e 'console.log("Node.js is working")'
```

node version က v24.14.1 ဖြစ်ရပါမယ်။ PATH မတွေ့ရင် System Properties > Environment Variables ထဲမှာ install path ပါမပါ စစ်ပါ။ Existing PATH တစ်ခုလုံးကို overwrite မလုပ်ပါနဲ့။

## 5. PowerShell npm.ps1 Error

`npm.ps1 cannot be loaded because running scripts is disabled` ဆိုရင် Node.js installation ပျက်တာ မဟုတ်ပါဘူး။ PowerShell execution policy ကြောင့်ပါ။

```powershell
Get-ExecutionPolicy -List
npm.cmd -v
npx.cmd -v
npm.cmd config get prefix
```

`.cmd` command ကို သုံးရုံနဲ့ အဆင်ပြေပါတယ်။ Company policy ရှိရင် execution policy ကို ပြောင်းမပစ်ပါနဲ့။ System-wide Unrestricted / Bypass မသတ်မှတ်ပါနဲ့။

## 6. Project Test

Existing project မှာ package-lock.json ရှိရင် project root ထဲကနေ run ပါ။

```powershell
npm.cmd ci
npm.cmd run
```

Project ရဲ့ package.json ထဲမှာ dev script ရှိရင် `npm.cmd run dev` နဲ့ စမ်းပါ။ Native module compile လိုရင် project လိုအပ်ချက်အတိုင်း Python နဲ့ Visual Studio Build Tools ထည့်ပါ။

## 7. Upgrade & Rollback

Upgrade လုပ်မယ့်အခါ app နဲ့ local dev server တွေကို ရပ်ထားပါ။ လက်ရှိ `node -v`၊ `npm.cmd ls -g --depth=0` နဲ့ project lockfile ကို မှတ်ထားပါ။ Approved version အသစ်ရဲ့ MSI ကို download ပြီး checksum/signature စစ်ကာ installer နဲ့ upgrade လုပ်ပါ။ Terminal အသစ်ဖွင့်ပြီး version၊ project build နဲ့ test ပြန်စစ်ပါ။

Downgrade လုပ်ရင် MSI က older version တင်ခွင့်မပြုနိုင်ပါဘူး။ အဲဒီအခါ Settings > Apps > Installed apps ကနေ Node.js ကို uninstall လုပ်ပြီး သိမ်းထားတဲ့ official MSI အဟောင်းကို ပြန် install ပါ။ Project data နဲ့ global npm package configuration ကို အရင် backup ယူထားပါ။ Version manager သုံးနေရင် အဲဒီ tool ရဲ့ upgrade/rollback နည်းကိုပဲ သုံးပါ။

## Useful Commands

| Command | အသုံးပြုပုံ |
| --- | --- |
| `node -v` | Node.js version |
| `npm.cmd -v` | npm version |
| `npx.cmd -v` | npx version |
| `where.exe node` | Node binary locations |
| `Get-Command node -All` | PATH precedence |
| `npm.cmd ls -g --depth=0` | Global npm packages |

## Troubleshooting

- `node is not recognized` — Terminal အသစ်ဖွင့်ပြီး PATH နဲ့ MSI installation စစ်ပါ။
- Version မတူရင် `where.exe node` နဲ့ duplicate installations ရှိမရှိ ကြည့်ပါ။
- npm TLS error ရရင် proxy နဲ့ CA certificate trust စစ်ပါ။ `strict-ssl=false` မသုံးပါနဲ့။
- WSL ထဲမှာ Node.js သုံးချင်ရင် Linux guide အတိုင်း WSL distribution ထဲ သီးသန့်တင်ပါ။ Windows node.exe နဲ့ Linux npm packages မရောပါနဲ့။

## References

- [Node.js v24.14.1 release and checksums](https://nodejs.org/en/blog/release/v24.14.1/)
- [Official downloads](https://nodejs.org/en/download/archive/v24.14.1)
- [Node.js platform requirements](https://github.com/nodejs/node/blob/v24.14.1/BUILDING.md)
- [Node.js guide index](../README.md)

ဒီ guide က installation နဲ့ verification လုပ်ဖို့ ရေးထားတာပါ။ Actual Windows installation test record မဟုတ်ပါဘူး။

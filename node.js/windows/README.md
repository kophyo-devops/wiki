# Node.js LTS ကို Windows မှာ Install လုပ်နည်း

> **Target:** Windows 11 x64 (supported release)  
> **Method:** Official MSI installer

Windows မှာ Node.js ကို official MSI installer နဲ့ တင်တာ အလွယ်ဆုံးပါ။ node၊ npm၊ npx နဲ့ PATH ကို installer က စီမံပေးပါတယ်။ Windows 10 သုံးနေရင် OS vendor support / ESU အခြေအနေကို အရင်စစ်ပါ။ Node.js က EOL OS ကို supported platform အနေနဲ့ မသတ်မှတ်ပါဘူး။ ARM64 စက်ဆို arm64 MSI ကို သီးသန့်ရွေးပါ။

## Version ရွေးပါ

2026-12-17 မှာ စစ်ထားတဲ့ supported LTS စာရင်းပါ။ သုံးမျိုးလုံး 2026-12-09 security release ဖြစ်ပါတယ်။

| Version | Codename | Status | EOL |
| --- | --- | --- | --- |
| [v26.15.0](https://nodejs.org/en/blog/release/v26.15.0/) | Lithium | Active LTS | 2029-04-30 |
| [v24.24.0](https://nodejs.org/en/blog/release/v24.24.0/) | Krypton | Maintenance LTS | 2028-04-30 |
| [v22.24.0](https://nodejs.org/en/blog/release/v22.24.0/) | Jod | Maintenance LTS | 2027-04-30 |

Project ရဲ့ `engines.node`၊ dependency နဲ့ CI/CD runtime ကို စစ်ပြီး version တစ်မျိုးရွေးပါ။ အသစ်စမယ့် project အတွက် Node.js 26 ကို ဦးစားပေးစဉ်းစားနိုင်ပါတယ်။ Node.js 20 နဲ့ အောက်က version တွေ EOL ဖြစ်နေပါပြီ။ နောက်ပိုင်း release အသစ်ထွက်ရင် [official release schedule](https://nodejs.org/en/about/previous-releases) နဲ့ [download archive](https://nodejs.org/en/download) ကို ပြန်စစ်ပါ။

## 1. Existing Installation စစ်ပါ

```powershell
winver
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture
Get-Command node,npm,npx -All -ErrorAction SilentlyContinue
where.exe node
```

Node.js ရှိပြီးသားဆို nvm-windows၊ MSI၊ winget ဘယ်နည်းနဲ့ install ထားလဲ စစ်ပါ။ Version manager နဲ့ MSI ကို မရောသုံးတာ ပိုကောင်းပါတယ်။

## 2. Official MSI Download

| Version | x64 MSI | ARM64 MSI | SHA-256 manifest |
| --- | --- | --- | --- |
| v26.15.0 | [Download](https://nodejs.org/dist/v26.15.0/node-v26.15.0-x64.msi) | [Download](https://nodejs.org/dist/v26.15.0/node-v26.15.0-arm64.msi) | [SHASUMS256.txt](https://nodejs.org/dist/v26.15.0/SHASUMS256.txt) |
| v24.24.0 | [Download](https://nodejs.org/dist/v24.24.0/node-v24.24.0-x64.msi) | [Download](https://nodejs.org/dist/v24.24.0/node-v24.24.0-arm64.msi) | [SHASUMS256.txt](https://nodejs.org/dist/v24.24.0/SHASUMS256.txt) |
| v22.24.0 | [Download](https://nodejs.org/dist/v22.24.0/node-v22.24.0-x64.msi) | [Download](https://nodejs.org/dist/v22.24.0/node-v22.24.0-arm64.msi) | [SHASUMS256.txt](https://nodejs.org/dist/v22.24.0/SHASUMS256.txt) |

Browser ကနေ download လုပ်လို့ရသလို PowerShell နဲ့လည်း ဆွဲလို့ရပါတယ်။ အောက်က block မှာ version နဲ့ architecture ရွေးပါ။ ရွေးထားတဲ့ release ရဲ့ official manifest ကနေ MSI checksum ယူပြီး စစ်ပါတယ်။

```powershell
$ErrorActionPreference = "Stop"
$work = Join-Path $HOME "Downloads"
New-Item -ItemType Directory -Path $work -Force | Out-Null
$version = Read-Host "Version (v26.15.0 / v24.24.0 / v22.24.0)"
if ($version -notin "v26.15.0","v24.24.0","v22.24.0") { throw "Choose a listed LTS version" }
$arch = Read-Host "Architecture (x64 / arm64)"
if ($arch -notin "x64","arm64") { throw "Unsupported architecture" }
$name = "node-$version-$arch.msi"
$base = "https://nodejs.org/dist/$version"
$msi = Join-Path $work $name
$manifest = Join-Path $work "SHASUMS256-$version.txt"
Invoke-WebRequest -Uri "$base/$name" -OutFile $msi
Invoke-WebRequest -Uri "$base/SHASUMS256.txt" -OutFile $manifest
$pattern = "^([0-9a-fA-F]{64})\s+\*?" + [regex]::Escape($name) + "$"
$matchesForFile = @(Get-Content $manifest | Where-Object { $_ -match $pattern })
if ($matchesForFile.Count -ne 1) { throw "Checksum entry missing or duplicated" }
$expected = [regex]::Match($matchesForFile[0], $pattern).Groups[1].Value
$actual = (Get-FileHash -Path $msi -Algorithm SHA256).Hash
if ($actual -ne $expected) { throw "SHA-256 mismatch. Do not install." }
Get-AuthenticodeSignature -FilePath $msi | Format-List Status, StatusMessage, SignerCertificate
if ((Get-AuthenticodeSignature -FilePath $msi).Status -ne "Valid") { throw "Signature verification failed." }
Write-Host "Installer verified: $msi"
```

Signature valid ဖြစ်ပြီး publisher ကိုလည်း စစ်ပြီးမှ install လုပ်ပါ။ MSI architecture ကို ကိုယ့် OS architecture နဲ့ ကိုက်အောင်ရွေးပါ။ HTTPS manifest checksum နဲ့ signed manifest verification မတူပါဘူး။ Organization policy လိုရင် trusted Node.js release keys နဲ့ signed SHASUMS ကိုပါ အတည်ပြုပါ။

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

node version က ကိုယ်ရွေးခဲ့တဲ့ v26.15.0၊ v24.24.0 သို့မဟုတ် v22.24.0 နဲ့ ကိုက်ရပါမယ်။ PATH မတွေ့ရင် System Properties > Environment Variables ထဲမှာ install path ပါမပါ စစ်ပါ။ Existing PATH တစ်ခုလုံးကို overwrite မလုပ်ပါနဲ့။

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

MSI နည်းမှာ တစ်ကြိမ်ကို active Node.js installation တစ်မျိုးပဲထားပါ။ Major version အများကြီးကို project အလိုက် ပြောင်းသုံးဖို့လိုရင် သီးခြား version manager နည်းသုံးပါ။ Upgrade လုပ်မယ့်အခါ app နဲ့ local dev server တွေကို ရပ်ထားပါ။ လက်ရှိ `node -v`၊ `npm.cmd ls -g --depth=0` နဲ့ project lockfile ကို မှတ်ထားပါ။ Approved version အသစ်ရဲ့ MSI ကို download ပြီး checksum/signature စစ်ကာ installer နဲ့ upgrade လုပ်ပါ။ Terminal အသစ်ဖွင့်ပြီး version၊ project build နဲ့ test ပြန်စစ်ပါ။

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

- [v26.15.0 release notes](https://nodejs.org/en/blog/release/v26.15.0/)
- [v26.15.0 platform requirements](https://github.com/nodejs/node/blob/v26.15.0/BUILDING.md)
- [v24.24.0 release notes](https://nodejs.org/en/blog/release/v24.24.0/)
- [v24.24.0 platform requirements](https://github.com/nodejs/node/blob/v24.24.0/BUILDING.md)
- [v22.24.0 release notes](https://nodejs.org/en/blog/release/v22.24.0/)
- [v22.24.0 platform requirements](https://github.com/nodejs/node/blob/v22.24.0/BUILDING.md)
- [Official release schedule](https://nodejs.org/en/about/previous-releases)
- [Release verification](https://github.com/nodejs/node#verifying-binaries)
- [အရင် v24.14.1 guide (historical)](./v24.14.1.md)
- [Node.js guide index](../README.md)

ဒီ guide က installation နဲ့ verification လုပ်ဖို့ ရေးထားတာပါ။ Actual Windows installation test record မဟုတ်ပါဘူး။

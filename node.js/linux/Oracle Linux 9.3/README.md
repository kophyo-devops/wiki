# Node.js LTS ကို Oracle Linux 9.3 မှာ Install လုပ်နည်း

> **Method:** Official Linux x64 tarball  
> **Node.js:** 26 / 24 / 22 LTS · Reviewed 2026-12-17

Node.js ကို package repo မချိတ်ဘဲ official binary တိုက်ရိုက်ချတဲ့နည်းပါ။ Server တစ်လုံးချင်းစီမှာ version တူအောင် ထိန်းချင်တဲ့အခါ အသုံးဝင်ပါတယ်။ npm နဲ့ npx ပါပြီးသားမို့ သီးသန့် install မလုပ်ရပါဘူး။

Oracle Linux မှာ DNF ကို dependency ထည့်ဖို့ပဲ သုံးထားပါတယ်။ AppStream module ပြောင်းတာ၊ repo အသစ်ထည့်တာ မလိုပါဘူး။ 9.3 ကို သီးသန့် target အနေနဲ့ ရေးထားပေမယ့် production မှာ Oracle Linux 9 ရဲ့ approved security updates နဲ့ supported maintenance level ကို သုံးပါ။ 9.3 မှာပဲ အမြဲ lock မလုပ်ထားပါနဲ့။

## Version ရွေးပါ

2026-12-17 မှာ စစ်ထားတဲ့ supported LTS စာရင်းပါ။ သုံးမျိုးလုံး 2026-12-09 security release ဖြစ်ပါတယ်။

| Version | Codename | Status | EOL |
| --- | --- | --- | --- |
| [v26.15.0](https://nodejs.org/en/blog/release/v26.15.0/) | Lithium | Active LTS | 2029-04-30 |
| [v24.24.0](https://nodejs.org/en/blog/release/v24.24.0/) | Krypton | Maintenance LTS | 2028-04-30 |
| [v22.24.0](https://nodejs.org/en/blog/release/v22.24.0/) | Jod | Maintenance LTS | 2027-04-30 |

Project ရဲ့ `engines.node`၊ dependency နဲ့ CI/CD runtime ကို စစ်ပြီး version တစ်မျိုးရွေးပါ။ အသစ်စမယ့် project အတွက် Node.js 26 ကို ဦးစားပေးစဉ်းစားနိုင်ပါတယ်။ Node.js 20 နဲ့ အောက်က version တွေ EOL ဖြစ်နေပါပြီ။ နောက်ပိုင်း release အသစ်ထွက်ရင် [official release schedule](https://nodejs.org/en/about/previous-releases) နဲ့ [download archive](https://nodejs.org/en/download) ကို ပြန်စစ်ပါ။

## 1. OS နဲ့ လက်ရှိ Node.js ကို စစ်ပါ

```bash
cat /etc/os-release
uname -m
uname -r
getconf GNU_LIBC_VERSION
rpm -q nodejs npm || true
rpm -q glibc libstdc++
type -a node npm npx 2>/dev/null || true
ls -ld /usr/local/nodejs /usr/local/bin/{node,npm,npx} 2>/dev/null || true
```

ID=ol, VERSION_ID="9.3" ဖြစ်ရပါမယ်။

ဒီ guide က x86_64 (amd64) GNU/Linux binary အတွက်ပါ။ Node.js major version တစ်ခုချင်းစီရဲ့ kernel၊ glibc၊ libstdc++ requirement ကို References ထဲက BUILDING.md နဲ့ စစ်ပါ။ Node.js 26 မှာ `libatomic.so.1` လိုပါတယ်။ ARM64 စက်ဆို version တူတဲ့ `linux-arm64.tar.xz` နဲ့ checksum ကို သုံးရပါမယ်။ Oracle Linux 9.3 အပါအဝင် host တစ်ခုချင်းစီမှာ library compatibility ကို စစ်ပြီးမှ service တင်ပါ။

Node.js ရှိပြီးသား server ဆိုရင် ဘယ်နည်းနဲ့ install ထားလဲ အရင်စစ်ပါ။ apt/dnf၊ nvm သို့မဟုတ် PM2 service သုံးနေတဲ့ host မှာ အဟောင်းကို အလွယ်တကူ ဖျက်မပစ်ပါနဲ့။

## 2. လိုအပ်တဲ့ package တွေ install လုပ်ပါ

```bash
sudo dnf install -y ca-certificates wget tar xz libstdc++ libatomic
```

OS package upgrade လိုရင် သီးသန့် maintenance window မှာ လုပ်ပါ။ Production service run နေရင်း full upgrade မလုပ်ပါနဲ့။

## 3. Download, SHA-256 Check နဲ့ Extract

| Version | Linux x64 tarball | SHA-256 manifest |
| --- | --- | --- |
| v26.15.0 | [Download](https://nodejs.org/dist/v26.15.0/node-v26.15.0-linux-x64.tar.xz) | [SHASUMS256.txt](https://nodejs.org/dist/v26.15.0/SHASUMS256.txt) |
| v24.24.0 | [Download](https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-x64.tar.xz) | [SHASUMS256.txt](https://nodejs.org/dist/v24.24.0/SHASUMS256.txt) |
| v22.24.0 | [Download](https://nodejs.org/dist/v22.24.0/node-v22.24.0-linux-x64.tar.xz) | [SHASUMS256.txt](https://nodejs.org/dist/v22.24.0/SHASUMS256.txt) |

Official release page မှာ tarball နဲ့ checksum နှစ်ခုလုံးရှိပါတယ်။ အောက်က block ကို Bash terminal မှာ တစ်ခုလုံး run ပါ။ Download ကို root နဲ့ မလုပ်ဘဲ checksum မှန်မှ system folder ထဲ extract လုပ်ထားပါတယ်။

```bash
(
  set -eu
  read -r -p "Node.js version (v26.15.0 / v24.24.0 / v22.24.0): " VERSION
  case "$VERSION" in
    v26.15.0|v24.24.0|v22.24.0) ;;
    *) echo "Choose a listed LTS version."; exit 1 ;;
  esac
  NAME="node-${VERSION}-linux-x64"
  ARCHIVE="${NAME}.tar.xz"
  BASE=/usr/local/nodejs-versions
  [ "$(uname -m)" = x86_64 ] || { echo "x64 host required"; exit 1; }
  [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
  WORKDIR=$(mktemp -d)
  cd "$WORKDIR"
  wget --https-only "https://nodejs.org/dist/${VERSION}/${ARCHIVE}"
  wget --https-only "https://nodejs.org/dist/${VERSION}/SHASUMS256.txt"
  ls -lh "$ARCHIVE"
  awk -v f="$ARCHIVE" '$2 == f { print; n++ } END { if (n != 1) exit 1 }' SHASUMS256.txt > selected.sha256
  sha256sum -c selected.sha256
  tar -tf "$ARCHIVE" >/dev/null
  sudo install -d -m 0755 "$BASE"
  if sudo test -e "$BASE/$NAME" || sudo test -L "$BASE/$NAME"; then
    echo "Version directory already exists; inspect it first."
    exit 1
  fi
  sudo tar --no-same-owner -xJf "$ARCHIVE" -C "$BASE"
  "$BASE/$NAME/bin/node" --version
  echo "Downloaded files: $WORKDIR"
)
```

`OK` မပြဘူး၊ download မပြီးဘူးဆိုရင် block က ရပ်သွားပါမယ်။ အမှားကို ဖြေရှင်းပြီးမှ ဆက်လုပ်ပါ။ ရွေးထားတဲ့ version ရဲ့ official SHASUMS256.txt ကို download လုပ်ပြီး file name အတိအကျနဲ့ checksum စစ်ထားပါတယ်။ HTTPS manifest နဲ့ checksum စစ်တာက signed manifest verification နဲ့ မတူပါဘူး။ ပိုတင်းကျပ်တဲ့ supply-chain policy ရှိရင် official signed SHASUMS ကို trusted release keys နဲ့ သီးသန့်အတည်ပြုပါ။

## 4. System Path နဲ့ Symlink ချိတ်ပါ

မူရင်း `/usr/local/nodejs` path ကို ဆက်သုံးထားပါတယ်။ အောက်က directory layout က v26.15.0 ဥပမာပါ။ Step 3 မှာ download လုပ်ခဲ့တဲ့ version ကိုပဲ ပြန်ရွေးပါ။ Binary အစစ်ကို version folder ထဲထားပြီး active version ကို symlink နဲ့ ရွေးထားတာပါ။ Version အဟောင်းကို မဖျက်ဘဲ ပြန်ပြောင်းနိုင်ပါတယ်။

```text
/usr/local/nodejs-versions/node-v26.15.0-linux-x64/
/usr/local/nodejs -> /usr/local/nodejs-versions/node-v26.15.0-linux-x64
/usr/local/bin/node -> /usr/local/nodejs/bin/node
/usr/local/bin/npm  -> /usr/local/nodejs/bin/npm
/usr/local/bin/npx  -> /usr/local/nodejs/bin/npx
```

အောက်က block က fresh installation အတွက်ပါ။ Existing path တွေရှိရင် အစားမထိုးဘဲ ရပ်ပါမယ်။

```bash
(
  set -eu
  read -r -p "Node.js version (v26.15.0 / v24.24.0 / v22.24.0): " VERSION
  case "$VERSION" in
    v26.15.0|v24.24.0|v22.24.0) ;;
    *) echo "Choose a listed LTS version."; exit 1 ;;
  esac
  TARGET="/usr/local/nodejs-versions/node-${VERSION}-linux-x64"
  test -x "$TARGET/bin/node"
  for p in /usr/local/nodejs /usr/local/bin/node /usr/local/bin/npm /usr/local/bin/npx; do
    if [ -e "$p" ] || [ -L "$p" ]; then
      echo "Existing path: $p — stop and inspect before replacing."
      exit 1
    fi
  done
  sudo ln -s "$TARGET" /usr/local/nodejs
  sudo ln -s /usr/local/nodejs/bin/node /usr/local/bin/node
  sudo ln -s /usr/local/nodejs/bin/npm /usr/local/bin/npm
  sudo ln -s /usr/local/nodejs/bin/npx /usr/local/bin/npx
)
```

## 5. PATH နဲ့ Version စစ်ပါ

```bash
hash -r
echo "$PATH"
command -v node
readlink -f /usr/local/bin/node
node -v
npm -v
npx -v
node -p 'process.execPath'
node -e 'console.log("Node.js is working")'
```

node version က ရွေးခဲ့တဲ့ v26.15.0၊ v24.24.0 သို့မဟုတ် v22.24.0 နဲ့ ကိုက်ရပါမယ်။ npm နဲ့ npx က bundled version ကို ပြပါမယ်။ `/usr/local/bin` PATH ထဲ မပါရင် လက်ရှိ shell အတွက် အောက်က command သုံးပြီး login profile မှာလည်း လိုအပ်သလို ပြင်ပါ။

```bash
export PATH="/usr/local/bin:$PATH"
```

## 6. လက်ရှိ Install အဟောင်းကို ပြောင်းမယ်ဆိုရင်

အရင် guide အတိုင်း `/usr/local/nodejs` ကို directory အစစ်အနေနဲ့ ထားဖူးရင် symlink အဖြစ် တန်းအစားထိုးလို့ မရပါဘူး။ `mv` ကို destination directory ရှိနေတဲ့အပေါ် ထပ် run ရင် folder အောက်မှာ နောက်ထပ် folder တစ်ခု ဝင်သွားနိုင်ပါတယ်။

Service owner နဲ့ maintenance window သတ်မှတ်ပါ။ App source၊ environment files၊ PM2 process list၊ global npm packages နဲ့ အဟောင်း binary path ကို မှတ်ထားပါ။

```bash
node -v
npm ls -g --depth=0
npm prefix -g
ls -ld /usr/local/nodejs /usr/local/bin/{node,npm,npx}
readlink -f /usr/local/bin/node
```

အဟောင်း directory ကို backup နာမည်တစ်ခုနဲ့ `mv -T` သုံးပြီး ရွှေ့ထားကာ `/usr/local/nodejs` ကို versioned target နဲ့ link ပြန်ချိတ်ရပါမယ်။ အဟောင်းက nvm သို့မဟုတ် OS package install ဆိုရင် ဒီ migration နည်းကို တန်းမသုံးပါနဲ့။ Existing links တွေက `/usr/local/nodejs/bin/` ကို တကယ်ညွှန်းနေမှ ဆက်လုပ်ပါ။ အဟောင်း binary ရှိတဲ့ service တွေကို ရပ်ပြီး backup path မရှိသေးတာ စစ်ပါ။

```bash
(
  set -eu
  test -d /usr/local/nodejs && test ! -L /usr/local/nodejs
  for name in node npm npx; do
    test "$(readlink "/usr/local/bin/$name")" = "/usr/local/nodejs/bin/$name" || exit 1
  done
  read -r -p "Node.js version (v26.15.0 / v24.24.0 / v22.24.0): " VERSION
  case "$VERSION" in
    v26.15.0|v24.24.0|v22.24.0) ;;
    *) echo "Choose a listed LTS version."; exit 1 ;;
  esac
  TARGET="/usr/local/nodejs-versions/node-${VERSION}-linux-x64"
  test -x "$TARGET/bin/node"
  BACKUP="/usr/local/nodejs-backup-$(date +%Y%m%d-%H%M%S)"
  test ! -e "$BACKUP" && test ! -L "$BACKUP"
  sudo mv -T /usr/local/nodejs "$BACKUP"
  if ! sudo ln -s "$TARGET" /usr/local/nodejs; then
    sudo mv -T "$BACKUP" /usr/local/nodejs
    exit 1
  fi
  echo "Previous directory: $BACKUP"
)
hash -r
node -v
```

Backup folder ကို မဖျက်သေးပါနဲ့။ Global npm packages နဲ့ service runtime ကို ပြန်စစ်ပါ။ Migration rollback လုပ်ရင် service ရပ်ပြီး active symlink ကို အဟောင်း backup directory ဆီ `ln -sfnT` နဲ့ ပြန်ညွှန်းနိုင်ပါတယ်။

## 7. Version Upgrade & Rollback

Version အသစ်တင်ဖို့ Step 3 ကို ပြန် run ပြီး supported version ရွေးပါ။ ဒီစာရင်းထက် အသစ်ထွက်လာရင် official release နဲ့ support status စစ်ပြီး `case` ထဲက version စာရင်းကို update လုပ်ပါ။ Checksum က version အလိုက် official manifest ကနေ ယူပါတယ်။ အဟောင်း folder ကို မဖျက်ဘဲ version အသစ် သီးခြားရောက်လာပါမယ်။ Application dependencies နဲ့ native addons ကို staging မှာ စမ်းပြီး service ရပ်ထားချိန်မှာ အောက်က block နဲ့ active version ပြောင်းပါ။

```bash
(
  set -eu
  read -r -p "Installed version (e.g. v26.15.0): " VERSION
  [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
  TARGET="/usr/local/nodejs-versions/node-${VERSION}-linux-x64"
  test -x "$TARGET/bin/node"
  test -L /usr/local/nodejs || { echo "Not a symlink; see migration notes."; exit 1; }
  for name in node npm npx; do
    test "$(readlink "/usr/local/bin/$name")" = "/usr/local/nodejs/bin/$name" || exit 1
  done
  echo "Previous target: $(readlink -f /usr/local/nodejs)"
  "$TARGET/bin/node" -v
  sudo ln -sfnT "$TARGET" /usr/local/nodejs
  /usr/local/nodejs/bin/node -v
)
hash -r
node -v
npm -v
npx -v
```

Previous target ကို မှတ်ထားပါ။ Upgrade မအောင်မြင်ရင် အရင်က အသုံးပြုခဲ့တဲ့ versioned folder ကို ဒီ block နဲ့ ပြန်ရွေးနိုင်ပါတယ်။ Backup migration directory ဆိုရင် target path ကို ကိုယ်တိုင် အတည်ပြုပြီး `/usr/local/nodejs` symlink ပြန်ညွှန်းပါ။ Node runtime ပြန်ပြောင်းရုံနဲ့ application data၊ dependency နဲ့ database migration တွေ အလိုအလျောက် rollback မဖြစ်ပါဘူး။

## 8. PM2 / systemd နဲ့ အသုံးပြုမယ်ဆိုရင်

Service user နဲ့ shell user တို့ PATH မတူနိုင်ပါတယ်။ systemd unit မှာ `/usr/local/nodejs/bin/node` လို absolute path သုံးတာ ရှင်းပါတယ်။ PM2 သုံးနေတယ်ဆို process list နဲ့ startup unit ကို စစ်ပြီး global PM2 package က version အသစ်မှာ ရှိမရှိ ကြည့်ပါ။ Global package တွေကို အဟောင်း folder ကနေ တန်း copy မလုပ်ဘဲ သတ်မှတ်ထားတဲ့ version နဲ့ ပြန် install လုပ်ပါ။ Upgrade ပြီးရင် service ကို စနစ်တကျ restart လုပ်ပြီး health check ပြန်စစ်ပါ။

Native addon build လိုတဲ့ project မှာသာ compiler နဲ့ Python ထပ်လိုပါတယ်။ Node.js binary ကို run ဖို့ အမြဲလိုတာ မဟုတ်ပါဘူး။

```bash
sudo dnf install -y gcc gcc-c++ make python3
```

Project မှာ lockfile ရှိရင် service user အနေနဲ့ project folder ထဲမှာ `npm ci` run ပါ။ Root နဲ့ application dependency install မလုပ်ပါနဲ့။

## Useful Commands

| Command | အသုံးပြုပုံ |
| --- | --- |
| `node -v` | Node.js version စစ်ရန် |
| `npm -v` | npm version |
| `npx -v` | npx version |
| `command -v node` | လက်ရှိ PATH ထဲက binary |
| `readlink -f /usr/local/nodejs` | Active version folder |
| `ls -la /usr/local/nodejs/bin` | Binary list |
| `npm ls -g --depth=0` | Global packages |

## Troubleshooting

- `node: command not found` — PATH နဲ့ symlink ကို စစ်ပါ။ Terminal အသစ်ဖွင့်ပါ။
- Version မတူရင် `type -a node npm npx` နဲ့ nvm / OS package precedence စစ်ပါ။
- `GLIBC` သို့မဟုတ် `GLIBCXX` error ရရင် OS library compatibility ကို စစ်ပါ။ System library ကို လက်ဖြင့် overwrite မလုပ်ပါနဲ့။
- Permission error ရရင် project owner နဲ့ npm prefix ကို စစ်ပါ။ `chmod -R 777` မသုံးပါနဲ့။
- npm registry / TLS error ရရင် DNS၊ proxy နဲ့ CA trust ကို စစ်ပါ။ TLS verification ပိတ်ပြီး မဖြေရှင်းပါနဲ့။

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
- [Linux guide index](../README.md)

မူရင်း installation note ကို အခြေခံပြီး versioned directory၊ checksum နဲ့ rollback အပိုင်း ထပ်ဖြည့်ထားပါတယ်။ ဒီ OS ပေါ်မှာ actual installation ပြန် run ထားတဲ့ test record မဟုတ်ပါဘူး။

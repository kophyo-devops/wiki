# Node.js v24.14.1 ကို Oracle Linux 9.3 မှာ Install လုပ်နည်း

> **Method:** Official Linux x64 tarball  
> **Node.js:** v24.14.1 (Krypton LTS, fixed reference version)

Node.js ကို package repo မချိတ်ဘဲ official binary တိုက်ရိုက်ချတဲ့နည်းပါ။ Server တစ်လုံးချင်းစီမှာ version တူအောင် ထိန်းချင်တဲ့အခါ အသုံးဝင်ပါတယ်။ npm နဲ့ npx ပါပြီးသားမို့ သီးသန့် install မလုပ်ရပါဘူး။

Oracle Linux မှာ DNF ကို dependency ထည့်ဖို့ပဲ သုံးထားပါတယ်။ AppStream module ပြောင်းတာ၊ repo အသစ်ထည့်တာ မလိုပါဘူး။ 9.3 ကို သီးသန့် target အနေနဲ့ ရေးထားပေမယ့် production မှာ Oracle Linux 9 ရဲ့ approved security updates နဲ့ supported maintenance level ကို သုံးပါ။ 9.3 မှာပဲ အမြဲ lock မလုပ်ထားပါနဲ့။

v24.14.1 ကို မူရင်း guide အတိုင်း သုံးထားပါတယ်။ နောက်ဆုံး security patch လို့ မဆိုလိုပါဘူး။ Production အတွက် လက်ရှိ [Node.js release](https://nodejs.org/en/download) ကို ပြန်စစ်ပြီး application နဲ့ ကိုက်တဲ့ supported patch version ကို ရွေးပါ။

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

ဒီ guide က x86_64 (amd64) အတွက်ပါ။ Node.js 24 official Linux binary အတွက် kernel 4.18+, glibc 2.28+ နဲ့ GLIBCXX_3.4.25 ရနိုင်တဲ့ libstdc++ လိုပါတယ်။ ARM64 ဆို [release archive](https://nodejs.org/dist/v24.14.1/) ထဲက arm64 tarball နဲ့ သက်ဆိုင်တဲ့ checksum ကို သုံးရပါမယ်။

Node.js ရှိပြီးသား server ဆိုရင် ဘယ်နည်းနဲ့ install ထားလဲ အရင်စစ်ပါ။ apt/dnf၊ nvm သို့မဟုတ် PM2 service သုံးနေတဲ့ host မှာ အဟောင်းကို အလွယ်တကူ ဖျက်မပစ်ပါနဲ့။

## 2. လိုအပ်တဲ့ package တွေ install လုပ်ပါ

```bash
sudo dnf install -y ca-certificates wget tar xz libstdc++
```

OS package upgrade လိုရင် သီးသန့် maintenance window မှာ လုပ်ပါ။ Production service run နေရင်း full upgrade မလုပ်ပါနဲ့။

## 3. Download, SHA-256 Check နဲ့ Extract

Official release page မှာ tarball နဲ့ checksum နှစ်ခုလုံးရှိပါတယ်။ အောက်က block ကို Bash terminal မှာ တစ်ခုလုံး run ပါ။ Download ကို root နဲ့ မလုပ်ဘဲ checksum မှန်မှ system folder ထဲ extract လုပ်ထားပါတယ်။

```bash
(
  set -eu
  VERSION=v24.14.1
  EXPECTED_SHA256=84d38715d449447117d05c3e71acd78daa49d5b1bfa8aacf610303920c3322be
  NAME="node-${VERSION}-linux-x64"
  ARCHIVE="${NAME}.tar.xz"
  BASE=/usr/local/nodejs-versions
  [ "$(uname -m)" = x86_64 ] || { echo "x64 host required"; exit 1; }
  [[ "$VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
  WORKDIR=$(mktemp -d)
  cd "$WORKDIR"
  wget "https://nodejs.org/dist/${VERSION}/${ARCHIVE}"
  ls -lh "$ARCHIVE"
  printf "%s  %s\n" "$EXPECTED_SHA256" "$ARCHIVE" | sha256sum -c -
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

`OK` မပြဘူး၊ download မပြီးဘူးဆိုရင် block က ရပ်သွားပါမယ်။ အမှားကို ဖြေရှင်းပြီးမှ ဆက်လုပ်ပါ။ SHA-256 တန်ဖိုးက v24.14.1 Linux x64 archive အတွက်ပါ။ Version ပြောင်းရင် checksum ပါပြောင်းရပါမယ်။ ပိုတင်းကျပ်တဲ့ supply-chain policy ရှိရင် official signed SHASUMS ကို trusted release keys နဲ့ သီးသန့်အတည်ပြုပါ။

## 4. System Path နဲ့ Symlink ချိတ်ပါ

မူရင်း `/usr/local/nodejs` path ကို ဆက်သုံးထားပါတယ်။ Binary အစစ်ကို version folder ထဲထားပြီး active version ကို symlink နဲ့ ရွေးထားတာပါ။ Version အဟောင်းကို မဖျက်ဘဲ ပြန်ပြောင်းနိုင်ပါတယ်။

```text
/usr/local/nodejs-versions/node-v24.14.1-linux-x64/
/usr/local/nodejs -> /usr/local/nodejs-versions/node-v24.14.1-linux-x64
/usr/local/bin/node -> /usr/local/nodejs/bin/node
/usr/local/bin/npm  -> /usr/local/nodejs/bin/npm
/usr/local/bin/npx  -> /usr/local/nodejs/bin/npx
```

အောက်က block က fresh installation အတွက်ပါ။ Existing path တွေရှိရင် အစားမထိုးဘဲ ရပ်ပါမယ်။

```bash
(
  set -eu
  TARGET=/usr/local/nodejs-versions/node-v24.14.1-linux-x64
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

node version က v24.14.1 ဖြစ်ရပါမယ်။ npm နဲ့ npx က bundled version ကို ပြပါမယ်။ `/usr/local/bin` PATH ထဲ မပါရင် လက်ရှိ shell အတွက် အောက်က command သုံးပြီး login profile မှာလည်း လိုအပ်သလို ပြင်ပါ။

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
  TARGET=/usr/local/nodejs-versions/node-v24.14.1-linux-x64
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

Version အသစ်တင်ဖို့ Step 3 ထဲက VERSION နဲ့ EXPECTED_SHA256 ကို approved release အတိုင်း ပြင်ပြီး block ပြန် run ပါ။ အဟောင်း folder ကို မဖျက်ဘဲ version အသစ် သီးခြားရောက်လာပါမယ်။ Application dependencies နဲ့ native addons ကို staging မှာ စမ်းပြီး service ရပ်ထားချိန်မှာ အောက်က block နဲ့ active version ပြောင်းပါ။

```bash
(
  set -eu
  read -r -p "Approved version (e.g. v24.14.1): " VERSION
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

- [Node.js v24.14.1 release and checksums](https://nodejs.org/en/blog/release/v24.14.1/)
- [Official binary archive](https://nodejs.org/dist/v24.14.1/)
- [Node.js v24.14.1 platform requirements](https://github.com/nodejs/node/blob/v24.14.1/BUILDING.md)
- [Linux guide index](../README.md)

မူရင်း installation note ကို အခြေခံပြီး versioned directory၊ checksum နဲ့ rollback အပိုင်း ထပ်ဖြည့်ထားပါတယ်။ ဒီ OS ပေါ်မှာ actual installation ပြန် run ထားတဲ့ test record မဟုတ်ပါဘူး။

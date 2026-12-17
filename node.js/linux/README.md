# Node.js on Linux

Linux Server တွေအတွက် official tarball installation နည်းပါ။ ကိုယ့် OS နဲ့ ကိုက်တဲ့ guide ကို ရွေးပါ။

## Supported LTS Versions

2026-12-17 မှာ စစ်ထားတဲ့ supported LTS စာရင်းပါ။ သုံးမျိုးလုံး 2026-12-09 security release ဖြစ်ပါတယ်။

| Version | Codename | Status | EOL |
| --- | --- | --- | --- |
| [v26.15.0](https://nodejs.org/en/blog/release/v26.15.0/) | Lithium | Active LTS | 2029-04-30 |
| [v24.24.0](https://nodejs.org/en/blog/release/v24.24.0/) | Krypton | Maintenance LTS | 2028-04-30 |
| [v22.24.0](https://nodejs.org/en/blog/release/v22.24.0/) | Jod | Maintenance LTS | 2027-04-30 |

Project ရဲ့ `engines.node`၊ dependency နဲ့ CI/CD runtime ကို စစ်ပြီး version တစ်မျိုးရွေးပါ။ အသစ်စမယ့် project အတွက် Node.js 26 ကို ဦးစားပေးစဉ်းစားနိုင်ပါတယ်။ Node.js 20 နဲ့ အောက်က version တွေ EOL ဖြစ်နေပါပြီ။ နောက်ပိုင်း release အသစ်ထွက်ရင် [official release schedule](https://nodejs.org/en/about/previous-releases) နဲ့ [download archive](https://nodejs.org/en/download) ကို ပြန်စစ်ပါ။

| Operating system | Guide |
| --- | --- |
| Ubuntu 24.04 LTS | [Installation](./24.04%20Lts/README.md) |
| Ubuntu 26.04.1 LTS | [Installation](./26.04.1%20Lts/README.md) |
| Oracle Linux 9.3 | [Installation](./Oracle%20Linux%209.3/README.md) |

OS နဲ့ architecture ကို အရင်စစ်ပါ။

```bash
cat /etc/os-release
uname -m
getconf GNU_LIBC_VERSION
```

Node.js 26 အတွက် `libatomic` runtime လိုပါတယ်။ Ubuntu မှာ `libatomic1`၊ Oracle Linux မှာ `libatomic` ထည့်ပါ။ Guide တွေအားလုံးမှာ x64 binary နဲ့ checksum၊ versioned folder၊ symlink၊ upgrade/rollback နဲ့ PM2/systemd အတွက် မှတ်ချက်တွေ ပါပါတယ်။

[Node.js guide index](../README.md)

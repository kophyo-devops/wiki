![Node.js logo](../assets/project-logos/nodejs.svg)

# Node.js Installation Notes

Server နဲ့ development workstation တွေအတွက် Node.js installation guide တွေကို OS အလိုက် ခွဲထားပါတယ်။ လက်ရှိ support ရှိတဲ့ LTS major version အားလုံးအတွက် guide ထားပြီး Linux မှာ official binary နဲ့ symlink၊ Windows မှာ official MSI နည်း သုံးထားပါတယ်။

## မာတိကာ (Table of Contents)

- [Supported LTS Versions](#toc-section-1)
- [Installation Guides](#toc-section-2)

<a name="toc-section-1"></a>

## Supported LTS Versions

2026-12-17 မှာ စစ်ထားတဲ့ supported LTS စာရင်းပါ။ သုံးမျိုးလုံး 2026-12-09 security release ဖြစ်ပါတယ်။

| Version | Codename | Status | EOL |
| --- | --- | --- | --- |
| [v26.15.0](https://nodejs.org/en/blog/release/v26.15.0/) | Lithium | Active LTS | 2029-04-30 |
| [v24.24.0](https://nodejs.org/en/blog/release/v24.24.0/) | Krypton | Maintenance LTS | 2028-04-30 |
| [v22.24.0](https://nodejs.org/en/blog/release/v22.24.0/) | Jod | Maintenance LTS | 2027-04-30 |

Project ရဲ့ `engines.node`၊ dependency နဲ့ CI/CD runtime ကို စစ်ပြီး version တစ်မျိုးရွေးပါ။ အသစ်စမယ့် project အတွက် Node.js 26 ကို ဦးစားပေးစဉ်းစားနိုင်ပါတယ်။ Node.js 20 နဲ့ အောက်က version တွေ EOL ဖြစ်နေပါပြီ။ နောက်ပိုင်း release အသစ်ထွက်ရင် [official release schedule](https://nodejs.org/en/about/previous-releases) နဲ့ [download archive](https://nodejs.org/en/download) ကို ပြန်စစ်ပါ။

<a name="toc-section-2"></a>

## Installation Guides


<img src="../assets/guide-diagrams/node-runtime.svg" alt="Node.js runtime — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://nodejs.org/en/learn/asynchronous-work/event-loop-timers-and-nexttick)

| Platform | Installation method | Guide |
| --- | --- | --- |
| Ubuntu 24.04 LTS | Official Linux x64 tarball | [Read guide](./linux/24.04%20Lts/README.md) |
| Ubuntu 26.04.1 LTS | Official Linux x64 tarball | [Read guide](./linux/26.04.1%20Lts/README.md) |
| Oracle Linux 9.3 | Official Linux x64 tarball | [Read guide](./linux/Oracle%20Linux%209.3/README.md) |
| Windows | Official MSI | [Read guide](./windows/README.md) |

Linux မှာ `/usr/local/nodejs` က active runtime ကို ညွှန်းထားတဲ့ symlink ဖြစ်ပြီး version အစစ်တွေကို `/usr/local/nodejs-versions/` အောက်မှာ သိမ်းပါတယ်။ Node.js ကို apt/dnf repository ကနေ install လုပ်ထားတာ မဟုတ်လို့ runtime security update ကို ကိုယ်တိုင် စီမံရပါမယ်။

အရင် v24.14.1 installation note တွေကို OS folder တစ်ခုချင်းစီထဲမှာ `v24.14.1.md` အနေနဲ့ သိမ်းထားပါတယ်။ ဒါက historical reference ပါ၊ လက်ရှိ security patch မဟုတ်ပါဘူး။

[Official Node.js releases](https://nodejs.org/en/download) · [Service configuration index](../Readme.md)

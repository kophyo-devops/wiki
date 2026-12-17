# Node.js Installation Notes

Server နဲ့ development workstation တွေအတွက် Node.js installation guide တွေကို OS အလိုက် ခွဲထားပါတယ်။ Version v24.14.1 ကို reference အနေနဲ့ သတ်မှတ်ထားပြီး Linux မှာ official binary နဲ့ symlink၊ Windows မှာ official MSI နည်း သုံးထားပါတယ်။

| Platform | Installation method | Guide |
| --- | --- | --- |
| Ubuntu 24.04 LTS | Official Linux x64 tarball | [Read guide](./linux/24.04%20Lts/README.md) |
| Ubuntu 26.04.1 LTS | Official Linux x64 tarball | [Read guide](./linux/26.04.1%20Lts/README.md) |
| Oracle Linux 9.3 | Official Linux x64 tarball | [Read guide](./linux/Oracle%20Linux%209.3/README.md) |
| Windows | Official MSI | [Read guide](./windows/README.md) |

Linux မှာ `/usr/local/nodejs` က active runtime ကို ညွှန်းထားတဲ့ symlink ဖြစ်ပြီး version အစစ်တွေကို `/usr/local/nodejs-versions/` အောက်မှာ သိမ်းပါတယ်။ Node.js ကို apt/dnf repository ကနေ install လုပ်ထားတာ မဟုတ်လို့ runtime security update ကို ကိုယ်တိုင် စီမံရပါမယ်။

Production မှာ application compatibility နဲ့ security patch ကို စစ်ပြီးမှ version တင်ပါ။ v24.14.1 က latest release လို့ မဆိုလိုပါဘူး။

[Official Node.js releases](https://nodejs.org/en/download) · [Service configuration index](../Readme.md)

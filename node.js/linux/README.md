# Node.js on Linux

Linux Server တွေအတွက် official tarball installation နည်းပါ။ ကိုယ့် OS နဲ့ ကိုက်တဲ့ guide ကို ရွေးပါ။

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

Guide တွေအားလုံးမှာ x64 binary နဲ့ checksum၊ versioned folder၊ symlink၊ upgrade/rollback နဲ့ PM2/systemd အတွက် မှတ်ချက်တွေ ပါပါတယ်။

[Node.js guide index](../README.md)

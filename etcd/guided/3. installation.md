[<- Back to Main](../Readme.md)

# etcd Install

etcd VM ၃ လုံးလုံးမှာ run ပါ။

installation မတင်ခင် os ရဲ့ architecture ကို အရင် စစ်ဖို့ လိုပါမယ် -

```bash
dpkg --print-architecture
```

ကျွန်တော်တို့ VM တွေမှာ အများအားဖြင့် -

> amd64
> 

ဖြစ်ပါတယ်။

Required packages:

```bash
sudo apt update
sudo apt install -y curl tar
```

Version variable:
```bash
ETCD_VER=v3.7.3
```

Download:
```bash
cd /tmp
```

```bash
curl -L \
"https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-amd64.tar.gz" \
-o "etcd-${ETCD_VER}-linux-amd64.tar.gz"
```

Official v3.7.3 release က ဒီ Linux pre-built archive ကို တိုက်ရိုက်ပေးထားပါတယ်။

Extract:

```bash
tar -xzf etcd-${ETCD_VER}-linux-amd64.tar.gz
```

Directory:
```bash
ls -l etcd-${ETCD_VER}-linux-amd64/
```

Folder အထဲမှာ -
> etcd</br>
> etcdctl</br>
> etcdutl</br>
> 

တွေရှိရပါမယ်။

Install:

```bash
sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcd \
  /usr/local/bin/etcd
```

```bash
sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcdctl \
  /usr/local/bin/etcdctl
```

```bash
sudo install -m 0755 \
  etcd-${ETCD_VER}-linux-amd64/etcdutl \
  /usr/local/bin/etcdutl
```

Official docs က pre-built binaries ကို extract ပြီး PATH ထဲက /usr/local/bin လို location မှာထားတဲ့နည်းကို အကြံပြုထားပါတယ်။

[Next Step -> Configuration](./configuration.md)


# Official Docker Compose generation

ဒီ scripts တွေက vendor tool ကို wrap လုပ်ထားတာပါ။ Production installation ကို အလိုအလျောက် start မလုပ်ပါ။ Template 1.2.1 အတွက် configuration keys ကို upstream docs/README မှ ရွေးထားပြီး actual runtime validation မလုပ်ရသေးပါ။ CLI / template mismatch ဖြစ်ရင် unknown key ကို ignore မလုပ်ဘဲ ရပ်ပါ။ 

## Usage

Linux host မှာ ဒီ directory ကို clone/copy လုပ်ပြီး:

~~~bash
cd suricata/07-siem-integration/clear-ndr
cp lab/profile.env.example lab/profile.env
nano lab/profile.env
bash scripts/init-stack.sh lab/profile.env "$HOME/clearndr-lab"
bash scripts/inspect-compose.sh "$HOME/clearndr-lab"
~~~

Profile ကို trusted file အဖြစ်သာ source လုပ်ပါ။ NIC နဲ့ HOME_NET ကို actual network အတိုင်း ပြင်ပါ။ Windows Docker Desktop + WSL2 မှာ Linux command သုံးလို့ရပေမယ့် WSL distro NIC နှင့် Docker VM NIC မတူနိုင်လို့ lab README အတိုင်း သီးခြားလုပ်ပါ။ Script က daemon-side NIC visibility ကို အတည်မပြုနိုင်ပါ။

## Compose manifest

Generated config directory ထဲ compose.yml (သို့) docker-compose.yml ကို ရှာပါ။ Script က config --quiet ဖြင့် parse စစ်ပြီး services/images list နဲ့ rendered manifest ကို evidence ထဲ သိမ်းပါတယ်။ Project name, env resolution, relative volume paths နဲ့ vendor wrapper behavior ကွာခြားနိုင်လို့ stamusctl ကို lifecycle command အတွက် primary အဖြစ် သုံးပါ။

~~~bash
cd "$HOME/clearndr-lab"
stamusctl config version
stamusctl config get
stamusctl compose ps
~~~

config get မှာ sensitive values ပါနိုင်ပါတယ်။ Output ကို Git/issue/chat မှာ အကုန်မတင်ပါနှင့်။ Review ပြီး isolated network ဖြစ်ကြောင်း အတည်ပြုမှ stamusctl compose up -d လုပ်ပါ။

## UAT / Production release record

- stamusctl binary version/hash and approved template version
- generated Compose file + config tree checksum (restricted storage)
- docker image inspect RepoDigests/Id for every runtime image; one-shot setup images included
- registry mirror and approved digest mapping; test a supported digest-pin workflow before promotion
- source rules / ruleset SHA256, configuration diff and approvals
- data schema versions, migration/restore evidence and UAT results

Rendered compose file မှာ secrets ပါနိုင်ပြီး generated paths တွေ host-specific ဖြစ်နိုင်တာကြောင့် repo ထဲ commit မလုပ်ပါနှင့်။ Image pinning ကို stamusctl update မှာ overwrite မဖြစ်အောင် UAT မှာ စစ်ပါ။ Generated Compose ကို manual change လုပ်ရင် source template override အဖြစ် version control ရှိရမယ်။ Runtime configs ကို export လုပ်ပြီး vendor lifecycle command က မျက်နှာမူနေတဲ့ manifest အတိအကျ verify လုပ်ပါ။

![OpenBao representative icon](../assets/project-icons/vault-header.svg)

# OpenBao — Enterprise Secrets Management

A bilingual (English / Myanmar) operational reference for deploying, configuring and using OpenBao to manage application secrets, credentials and access policies. Includes server setup, TLS, authentication, authorization, application integration and maintenance. The examples require environment-specific validation before production use.

Database credentials၊ API keys၊ TLS certificates နဲ့ application မှာသုံးတဲ့ secret တွေကို တစ်နေရာတည်းကနေ စီမံချင်ရင် OpenBao သုံးလို့ရပါတယ်။

ဒီ repo မှာ OpenBao server တင်တာကစပြီး user account ဆောက်တာ၊ permission ခွဲပေးတာနဲ့ application ကနေ secret ယူသုံးတဲ့အထိ မှတ်စုလုပ်ထားပါတယ်။

## မာတိကာ (Table of Contents)

- [Documentation](#toc-section-1)
- [Repository Structure](#toc-section-2)
- [Installation & Configuration](#toc-section-3)
- [User Guide](#toc-section-4)
- [Reference Environment](#toc-section-5)
- [Getting Started](#toc-section-6)
- [Security Guidelines](#toc-section-7)
- [Official References](#toc-section-8)

<a name="toc-section-1"></a>

## Documentation

Server setup နဲ့ အသုံးပြုပုံကို guide နှစ်ခု ခွဲရေးထားပါတယ်။

| Guide | Description |
| --- | --- |
| [Installation & Configuration Guide](./OpenBao_Installation_Configuration.md) | System Administrator နဲ့ DevOps Engineer တွေအတွက် Server Setup, Configuration, Security နဲ့ Maintenance |
| [User Guide](./OpenBao_User_Guide.md) | Administrator နဲ့ Developer တွေအတွက် User Management, Permissions, Secret Management နဲ့ Application Integration |

<a name="toc-section-2"></a>

## Repository Structure

```text
.
├── Readme.md
├── OpenBao_Installation_Configuration.md
└── OpenBao_User_Guide.md
```

<a name="toc-section-3"></a>

## Installation & Configuration

OpenBao ကို အသစ်တင်မယ်ဆိုရင် ဒီ guide ကနေ စပါ။ Server ရှိပြီးသားဆိုရင် configuration နဲ့ maintenance အပိုင်းကို ပြန်ကြည့်လို့ရပါတယ်။

- System Architecture, VM Requirements and Network Ports
- Ubuntu, Docker Engine and Docker Compose Installation
- Fresh Installation and Existing Deployment Inspection
- OpenBao Server Configuration and Integrated Storage (Raft)
- Initialization, Seal and Unseal
- Self-Signed Certificate, Internal CA, DNS and Nginx Reverse Proxy
- Audit Logging, Monitoring and Health Checks
- Backup, Restore and Disaster Recovery
- High Availability (HA), Upgrade and Rollback
- Security Hardening and Infrastructure Troubleshooting
- Native Ubuntu and Windows Docker Desktop Setup
- Deployment Acceptance Checklist

[Read Installation & Configuration Guide](./OpenBao_Installation_Configuration.md)

<a name="toc-section-4"></a>

## User Guide


<img src="../assets/guide-diagrams/openbao-ui.svg" alt="OpenBao Web UI — illustrative reference" width="960" />

*UI အကြမ်းဖျဉ်း နမူနာပုံ — Official Screenshot မဟုတ်ပါ။* [Official reference](https://openbao.org/docs/configuration/ui/)

Server အဆင်သင့်ဖြစ်ရင် user account ဆောက်တာ၊ project အလိုက် permission ခွဲတာနဲ့ application ကနေ secret ယူသုံးတာကို ဒီ guide အတိုင်း ဆက်လုပ်ပါ။

- Authentication Methods and Token Lifecycle
- Administrator, Developer and Read-only Accounts
- Web UI and CLI Usage
- ACL Policies and Role-Based Access Control (RBAC)
- KV Version 2 Secrets Engine
- Identity Groups, LDAP and OIDC / SSO
- AppRole Authentication and Application Integration
- Bun / Node.js and OpenBao Agent
- PostgreSQL Dynamic Credentials
- PKI and Transit Secrets Engines
- Login Errors, Permission Troubleshooting and User Offboarding
- User and Access Acceptance Checklist

[Read User Guide](./OpenBao_User_Guide.md)

<a name="toc-section-5"></a>

## Reference Environment

Installation နဲ့ configuration နမူနာတွေကို အောက်က environment အတိုင်း ရေးထားပါတယ်။

| Component | Reference |
| --- | --- |
| Operating System | Ubuntu 26.04.1 LTS |
| OpenBao | 2.7.x (Docker image: 2.7.3) |
| Deployment | Docker Compose |
| Storage | Integrated Storage (Raft) |
| Reverse Proxy | Nginx |
| TLS | Internal CA / Self-Signed Certificate (Lab) |
| Human Authentication | Userpass / OIDC / LDAP |
| Application Authentication | AppRole |
| Access Control | ACL Policies / RBAC |
| Secrets Management | KV v2, Database, PKI, Transit |

IP Address, Domain Name, Username နဲ့ Project Name တွေကို ကိုယ့် Environment နဲ့ ကိုက်ညီအောင် ပြောင်းသုံးပါ။ Version မတူရင် Command နဲ့ Configuration တချို့ ကွာနိုင်တဲ့အတွက် Production မှာ မသုံးခင် Staging မှာ အရင်စမ်းသပ်ပါ။

<a name="toc-section-6"></a>

## Getting Started

1. [Installation & Configuration Guide](./OpenBao_Installation_Configuration.md) အတိုင်း OpenBao ကို Install လုပ်ပါ။ Server ရှိပြီးသားဆိုရင် Existing Deployment Inspection အပိုင်းကနေ စပါ။
2. Initialization, Unseal, HTTPS နဲ့ Health Check တွေ အလုပ်လုပ်မလုပ် စစ်ပါ။
3. [User Guide](./OpenBao_User_Guide.md) အတိုင်း Authentication Methods, ACL Policies နဲ့ User Accounts တွေ ပြင်ဆင်ပါ။
4. User နဲ့ Application တစ်ခုချင်းစီကို လိုအပ်တဲ့ Secret Access ပဲ ပေးပါ။
5. Audit Logging, Monitoring, Backup နဲ့ Restore အဆင်ပြေကြောင်း စစ်ပြီးမှ Production မှာ သုံးပါ။

<a name="toc-section-7"></a>

## Security Guidelines

- Root Token ကို Initial Setup နဲ့ Emergency Recovery အတွက်ပဲ သုံးပါ။
- Developer တစ်ယောက်ချင်းစီအတွက် Account သီးသန့်ဆောက်ပြီး လိုအပ်တဲ့ Permission ပဲ ပေးပါ။
- UAT နဲ့ Production Secrets တွေရဲ့ Access Control ကို သီးခြားထားပါ။
- Application တွေအတွက် AppRole ဒါမှမဟုတ် သက်ဆိုင်ရာ Workload Authentication ကို သုံးပါ။
- HTTPS သုံးပါ။ Production မှာ TLS Certificate Verification ကို မပိတ်ပါနဲ့။
- Root Token, Unseal Keys, Passwords, Private Keys, Secret IDs, တကယ်အသုံးပြုနေတဲ့ `.env` Files, Audit Logs နဲ့ Backup Files တွေကို Git Repository ပေါ် မတင်ပါနဲ့။
- အသုံးပြုနေဆဲ Server မှာ `operator init` ပြန်လုပ်တာ၊ Storage Volume ဖျက်တာ၊ Auth Method disable လုပ်တာမျိုး မလုပ်ခင် သက်ရောက်မှုနဲ့ Recovery Procedure ကို အရင်စစ်ပါ။
- Backup ပုံမှန်ယူပြီး Restore လုပ်လို့ရမရ စမ်းသပ်ထားပါ။

<a name="toc-section-8"></a>

## Official References

| Resource | Link |
| --- | --- |
| OpenBao Documentation | [openbao.org/docs](https://openbao.org/docs/) |
| OpenBao Source Code | [github.com/openbao/openbao](https://github.com/openbao/openbao) |
| OpenBao Releases | [Release Notes](https://github.com/openbao/openbao/releases) |
| OpenBao HTTP API | [API Documentation](https://openbao.org/api-docs/) |
| OpenBao CLI | [CLI Reference](https://openbao.org/docs/commands/) |
| Docker Engine | [Docker Documentation](https://docs.docker.com/engine/install/ubuntu/) |
| Nginx | [Nginx Documentation](https://nginx.org/en/docs/) |

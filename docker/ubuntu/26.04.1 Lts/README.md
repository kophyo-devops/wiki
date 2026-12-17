# Ubuntu 26.04 LTS — Docker Engine Installation Guide

> Production-friendly installation runbook  
> **Revision:** 1.1 | **Documentation reviewed:** 17 December 2026  
> **Target:** Ubuntu 26.04 LTS (Resolute) Server | **Method:** Official Docker APT repository

## Purpose

A repeatable procedure for installing Docker Engine, containerd, Docker Buildx and Docker Compose on Ubuntu 26.04 LTS. Intended for fresh server installations, VM deployments and infrastructure documentation. Existing production hosts require a separate change plan and maintenance window.

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Update Ubuntu](#2-update-ubuntu)
3. [Check conflicting packages](#3-check--remove-conflicting-docker-packages)
4. [Install prerequisites](#4-install-prerequisites)
5. [Add Docker GPG key](#5-add-docker-official-gpg-key)
6. [Configure APT repository](#6-add-docker-official-apt-repository)
7. [Install Docker Engine and Compose](#7-install-docker-engine--compose)
8. [Verify Docker service](#8-verify-docker-service)
9. [Verify versions and runtime](#9-verify-versions--runtime)
10. [Test installation](#10-test-installation)
11. [Optional non-sudo access](#11-optional-use-docker-without-sudo)
12. [Docker Compose](#12-docker-compose)
13. [Firewall and networking](#13-production-firewall-warning)
14. [Production baseline](#14-production-baseline)
15. [Log rotation](#15-recommended-docker-log-rotation)
16. [Installation checklist](#16-installation-checklist)
17. [Quick install](#17-quick-install--fresh-ubuntu-2604-lts)
18. [Official references](#18-official-references)
19. [Troubleshooting](#19-troubleshooting)
20. [Installation record](#20-installation-record)

---

## 1. Prerequisites

- Ubuntu 26.04 LTS server (64-bit).
- A user with `sudo` privileges.
- Internet connectivity and working DNS to Ubuntu repositories, Docker's repository and Docker Hub (or approved mirrors).
- Sufficient disk space and memory for planned workloads.
- For production, approved SSH access, firewall policy, backups, monitoring and change window.

Verify the operating system and architecture:

```bash
cat /etc/os-release
uname -a
dpkg --print-architecture
df -h
```

Expected OS values: `VERSION_ID="26.04"` and `VERSION_CODENAME=resolute`. Typical server architectures are `amd64` or `arm64`.

## 2. Update Ubuntu

```bash
sudo apt update
sudo apt upgrade -y
```

On an existing production host, review proposed upgrades and schedule the reboot before executing these commands. Reboot a fresh host after updates, or when required by the upgrade:

```bash
sudo reboot
```

Reconnect through SSH and verify the system is available before continuing.

## 3. Check / Remove Conflicting Docker Packages

Inspect existing installations:

```bash
dpkg -l | grep -E 'docker|containerd|runc'
docker --version 2>/dev/null || true
```

For a fresh server, remove installed conflicting distribution packages. First review the simulated removal:

```bash
conflicts=$(dpkg-query -W -f='${db:Status-Status} ${Package}\n' \
  docker.io docker-compose docker-compose-v2 docker-doc docker-buildx \
  podman-docker containerd runc 2>/dev/null | awk '$1 == "installed" {print $2}')
if [ -n "$conflicts" ]; then
  sudo apt -s remove $conflicts
fi
```

After reviewing the result, in the same shell:

```bash
if [ -n "$conflicts" ]; then
  sudo apt remove $conflicts
fi
```

> **Warning:** Do not remove packages from an active Docker or Kubernetes host without assessing dependencies and downtime. Inspect running workloads, networks, volumes, bind mounts, storage locations and backups first. Package removal does not automatically delete Docker data. Never delete `/var/lib/docker` or `/var/lib/containerd` as part of routine installation.

## 4. Install Prerequisites

```bash
sudo apt update
sudo apt install -y ca-certificates curl
```

## 5. Add Docker Official GPG Key

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

Verify the key file exists:

```bash
ls -l /etc/apt/keyrings/docker.asc
```

## 6. Add Docker Official APT Repository

Create a Deb822-format APT source. Copy the entire block; the closing `EOF` must be on its own line.

```bash
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

Refresh the package index and check the candidate:

```bash
sudo apt update
cat /etc/apt/sources.list.d/docker.sources
apt-cache policy docker-ce
```

Expected: the suite is `resolute` and the Docker CE candidate is available from `download.docker.com`. Stop and investigate any APT errors or missing candidate before continuing. Check for duplicate Docker repository entries on previously configured hosts.

## 7. Install Docker Engine + Compose

```bash
sudo apt install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin
```

| Package | Purpose |
| --- | --- |
| `docker-ce` | Docker Engine daemon |
| `docker-ce-cli` | Docker CLI |
| `containerd.io` | Container runtime and bundled low-level runtime |
| `docker-buildx-plugin` | Extended image-building capabilities |
| `docker-compose-plugin` | Integrated `docker compose` CLI |

This installs the current candidate versions from the stable repository. For a controlled production rollout, select and test approved versions before deploying them across multiple servers.

```bash
apt list --all-versions docker-ce
apt-cache policy docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Record the installed package versions for reproducibility:

```bash
dpkg-query -W docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

## 8. Verify Docker Service

```bash
sudo systemctl status docker --no-pager
sudo systemctl status containerd --no-pager
```

Start and enable services explicitly if necessary:

```bash
sudo systemctl enable --now containerd.service
sudo systemctl enable --now docker.service
```

```bash
systemctl is-active docker containerd
systemctl is-enabled docker containerd
```

Expected: `active` and `enabled` for both services.

## 9. Verify Versions / Runtime

```bash
docker --version
docker compose version
docker buildx version
containerd --version
sudo docker version
sudo docker info
```

Review server version, runtime, storage, logging driver and security options. Use `sudo` for daemon operations until non-sudo access has been explicitly approved.

## 10. Test Installation

```bash
sudo docker run --rm hello-world
```

Expected: the output contains `Hello from Docker!` and the command exits successfully. This verifies basic image pull and container execution, not application or production readiness.

## 11. Optional: Use Docker Without sudo

Only for approved trusted operators:

```bash
sudo usermod -aG docker "$USER"
```

Log out and back in, or activate the group for a new shell:

```bash
newgrp docker
```

```bash
id
docker ps
```

> **Security:** Access to the Docker daemon through the `docker` group effectively grants host-root capabilities. Keep `sudo`-based access if group membership is not approved. Consider rootless Docker when appropriate.

## 12. Docker Compose

Use `docker compose`, rather than the legacy standalone `docker-compose` command. Run the following from a directory containing your Compose configuration:

```bash
docker compose version
sudo docker compose config -q
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs -f
```

Press `Ctrl+C` to stop following logs without stopping services.

To stop and remove the project's containers and managed networks when intended:

```bash
sudo docker compose down
```

Do not add `-v` unless volume removal is intentional and backups have been verified. Anonymous volumes may not be automatically reattached on subsequent starts. Production data should use deliberately managed named volumes or bind mounts.

## 13. Production Firewall Warning

Published Docker ports can bypass ordinary UFW rules because of Docker's network address translation and forwarding behavior. Do not assume that `ufw deny` alone blocks access to every published service.

For the default iptables firewall backend, implement approved forwarding restrictions using `DOCKER-USER` and validate IPv4/IPv6 as applicable. The nftables backend requires a different policy approach; do not assume `DOCKER-USER` exists there. Avoid disabling Docker's firewall management without an engineered replacement.

### Recommended exposure model

```text
Internet / Approved clients
             |
             v
      Perimeter firewall
             |
             v
       Reverse proxy (80/443)
             |
             v
       Application containers
             |
             v
  Private network: PostgreSQL / Redis

SSH (22) <-- Management network / Approved source IPs
```

For a reverse proxy running directly on the host, bind application ports to loopback where appropriate:

```yaml
services:
  app:
    # Example only: replace with the approved application image.
    image: your-app:approved-version
    ports:
      - "127.0.0.1:3000:3000"
```

For a containerized reverse proxy, use a shared user-defined network with the application and publish only the proxy's required ports. Avoid publishing database ports unless explicitly required and restricted.

Review exposure:

```bash
sudo ss -lntup
sudo docker ps --format 'table {{.Names}}\t{{.Ports}}'
sudo iptables -S DOCKER-USER
sudo ip6tables -S DOCKER-USER
```

The last two checks apply to the iptables backend; a chain may be absent depending on configuration. Verify access from both approved and unapproved network segments. Host listener inspection alone is not sufficient to identify all NAT-published ports.

## 14. Production Baseline

| Area | Recommended baseline |
| --- | --- |
| Package source | Official Docker APT repository |
| Updates | Tested OS and runtime security updates, scheduled rollouts |
| SSH | Key authentication; restrict source networks; disable password/root login where policy allows and alternative access has been tested |
| Firewall | Least exposure; validate forwarded and published ports |
| Networking | Separate public-facing and internal workloads |
| Reverse proxy | Approved HTTPS ingress and certificate policy |
| Images | Trusted registries, approved versions or digests, vulnerability review |
| Privileges | Avoid unnecessary privileged containers, capabilities and Docker socket mounts |
| Secrets | Approved secret management; do not commit credentials |
| Logging | Rotation and centralized collection as required |
| Persistence | Defined volumes, database-consistent backups and restore tests |
| Monitoring | CPU, memory, disk, container health and service availability |
| Host security | Keep AppArmor enabled unless formally exempted |
| Change control | Record versions, evidence, operator and rollback plan |

## 15. Recommended Docker Log Rotation

Docker's default `json-file` logs can grow without rotation settings. Configure bounded local logs or an approved alternative logging driver.

Create the configuration directory and back up any existing configuration:

```bash
sudo install -d -m 0755 /etc/docker
if sudo test -f /etc/docker/daemon.json; then
  sudo cp -a /etc/docker/daemon.json \
    "/etc/docker/daemon.json.bak.$(date +%Y%m%d%H%M%S)"
fi
sudoedit /etc/docker/daemon.json
```

Example configuration for a fresh host:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

If the file already contains settings, merge these keys into the existing JSON object; do not overwrite unrelated configuration.

Validate before restarting:

```bash
sudo dockerd --validate --config-file=/etc/docker/daemon.json
```

Only after successful validation and during an approved maintenance window if workloads are running:

```bash
sudo systemctl restart docker
sudo systemctl is-active docker
sudo docker info --format '{{.LoggingDriver}}'
```

Verify the effective settings on a newly created test container:

```bash
sudo docker run --name log-rotation-test hello-world
sudo docker inspect --format '{{json .HostConfig.LogConfig}}' log-rotation-test
sudo docker rm log-rotation-test
```

Existing containers need to be recreated to adopt new daemon logging defaults (unless overridden by container-specific settings). Plan recreation and confirm persistent data is safe. A daemon restart can interrupt workloads; it is not a substitute for planned recreation.

## 16. Installation Checklist

- [ ] Ubuntu version and architecture verified.
- [ ] Host storage and resources reviewed.
- [ ] OS updated and rebooted if required.
- [ ] Conflicting packages assessed and removed if necessary.
- [ ] Docker GPG key installed.
- [ ] Official repository configured; correct suite and candidate verified.
- [ ] Docker Engine and CLI installed.
- [ ] containerd, Buildx and Compose installed.
- [ ] Docker and containerd services active and enabled.
- [ ] Installed versions recorded.
- [ ] `hello-world` test passed.
- [ ] `docker info` reviewed.
- [ ] Docker group access reviewed.
- [ ] Firewall and published-port policy tested.
- [ ] SSH hardening completed.
- [ ] Logging policy configured and validated.
- [ ] Backup and monitoring configured; restore tested as applicable.
- [ ] Installation evidence and change record completed.

## 17. Quick Install — Fresh Ubuntu 26.04 LTS

Use only after confirming this is a fresh Ubuntu 26.04 server and checking/removing conflicting packages using Section 3. Run in Bash. This is an installation shortcut, not the complete production baseline.

Update first, review reboot requirements, then reconnect if a reboot is needed:

```bash
sudo apt update && sudo apt upgrade -y
```

Install after the update is complete:

```bash
(
  set -e
  . /etc/os-release
  if [ "$ID" != ubuntu ] || [ "$VERSION_ID" != 26.04 ]; then
    echo 'This quick install requires Ubuntu 26.04.' >&2
    exit 1
  fi

  sudo apt update
  sudo apt install -y ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

  sudo apt update
  apt-cache policy docker-ce
  sudo apt install -y docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin
  sudo systemctl enable --now containerd.service docker.service
  systemctl is-active docker containerd
  sudo docker run --rm hello-world
  docker compose version
)
```

Complete the firewall, logging, backup and monitoring steps before production use.

## 18. Official References

- [Install Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
- [Linux post-installation steps](https://docs.docker.com/engine/install/linux-postinstall/)
- [Install Docker Compose plugin](https://docs.docker.com/compose/install/linux/)
- [Packet filtering and firewalls](https://docs.docker.com/engine/network/packet-filtering-firewalls/)
- [Docker with iptables](https://docs.docker.com/engine/network/firewall-iptables/)
- [Docker with nftables](https://docs.docker.com/engine/network/firewall-nftables/)
- [JSON file logging driver](https://docs.docker.com/engine/logging/drivers/json-file/)

**Compatibility note:** Docker's Ubuntu installation documentation, checked on 17 December 2026, includes Ubuntu 26.04 LTS (Resolute). No Docker version is hard-coded; APT resolves the available candidate. Version selection should follow the organization's change policy.

## 19. Troubleshooting

| Symptom | Initial diagnostic |
| --- | --- |
| No `docker-ce` candidate | Check the source file, suite, architecture and `sudo apt update` output. |
| GPG or APT signature error | Check key file permissions, `Signed-By`, system time and duplicate source entries. Do not disable signature verification. |
| Docker daemon not running | Check `systemctl status docker` and service logs. |
| Permission denied on Docker socket | Use `sudo`, or verify authorized group membership and start a new login session. |
| Cannot pull images | Check DNS, outbound firewall, proxy, registry authentication and TLS trust. |
| Port already in use | Inspect host listeners and other published container ports. |
| Disk usage growing | Check image, volume and container usage; review logging and application storage. Do not blindly prune volumes. |

Diagnostic commands:

```bash
sudo journalctl -u docker -u containerd -n 100 --no-pager
sudo systemctl status docker containerd --no-pager
sudo docker info
sudo docker system df
sudo docker ps -a
sudo ss -lntup
getent hosts download.docker.com registry-1.docker.io
```

## 20. Installation Record

| Field | Value |
| --- | --- |
| Hostname / VM name | |
| Management IP | |
| Environment (DEV / UAT / PROD) | |
| Ubuntu release / kernel | |
| Docker Engine version | |
| containerd version | |
| Buildx / Compose versions | |
| Installation date | |
| Operator | |
| Change / ticket reference | |
| Verification result | Pending execution |
| Firewall / backup / monitoring review | |
| Reviewer / approval | |

---

**Validation scope:** This runbook was reviewed against official Docker documentation. The commands have not been executed on a target Ubuntu 26.04 server as part of this document preparation. Validate in a staging VM before production rollout.

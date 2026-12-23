![Docker logo](../../assets/project-logos/docker.svg)

# Docker Installation & Operations

A centralized collection of Docker installation guides, configuration references, and operational runbooks for Ubuntu and Windows environments.

This repository is intended for system administrators, DevOps engineers, and developers who need a consistent, repeatable approach to setting up and maintaining Docker across development, testing, and production environments.

## မာတိကာ (Table of Contents)

- [Documentation Index](#toc-section-1)
- [Documentation Scope](#toc-section-2)
- [Getting Started](#toc-section-3)
- [Common Docker Commands](#toc-section-4)
- [Production Standards](#toc-section-5)
- [Runbook Standards](#toc-section-6)
- [Official References](#toc-section-7)
- [Maintenance](#toc-section-8)

<a name="toc-section-1"></a>

## Documentation Index


<img src="../../assets/guide-diagrams/docker-architecture.svg" alt="Docker architecture — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://docs.docker.com/get-started/docker-overview/)

| Platform | Documentation |
| --- | --- |
| Ubuntu | [Docker Engine for Ubuntu](ubuntu/) |
| Windows | [Docker Desktop for Windows](window/) |

Choose the guide that matches your operating system and release. Do not reuse distribution-specific repository commands without checking the target OS.

<a name="toc-section-2"></a>

## Documentation Scope

The platform-specific guides are intended to cover:

- Docker Engine and Docker Compose installation
- Official package repositories and installation prerequisites
- Service startup, boot enablement, and runtime verification
- Container, image, volume, and network management
- Security, firewall, and published-port configuration
- Logging, backup, monitoring, and troubleshooting
- Upgrades and operational best practices

<a name="toc-section-3"></a>

## Getting Started

### Ubuntu

Identify the target operating system and architecture before selecting an installation guide:

```bash
cat /etc/os-release
uname -r
dpkg --print-architecture
```

Follow the appropriate Ubuntu guide from the documentation index. Use Docker Engine with the Docker Compose plugin for server installations.

### Windows

For Windows development and testing, follow the [Docker Desktop installation guide](window/README.md). It covers WSL 2 setup, Docker Desktop installation, CLI verification, NGINX and Compose labs, and troubleshooting.

### Installation Verification

After installation, verify the Docker client, engine connectivity, and Compose plugin:

```bash
docker --version
docker version
docker compose version
docker info
docker run --rm hello-world
```

On Linux, use `sudo` for Docker commands if your account does not have authorized access to the Docker daemon. On Windows, ensure Docker Desktop is running. The `hello-world` test requires access to the image registry unless the image is already cached.

<a name="toc-section-4"></a>

## Common Docker Commands

| Command | Description |
| --- | --- |
| `docker ps` | List running containers |
| `docker ps -a` | List all containers |
| `docker images` | List local images |
| `docker network ls` | List Docker networks |
| `docker volume ls` | List Docker volumes |
| `docker logs <container>` | View container logs |
| `docker stats` | Monitor container resource usage |
| `docker system df` | Inspect Docker disk usage |
| `docker compose up -d` | Start Compose services in the background |
| `docker compose ps` | Check Compose service status |
| `docker compose logs -f` | Follow Compose service logs |
| `docker compose down` | Stop and remove Compose-managed containers and networks |

Run Compose commands from the directory containing the relevant Compose configuration, or specify the configuration with `-f`.

<a name="toc-section-5"></a>

## Production Standards

- Install Docker from official sources and use supported OS releases.
- Review and test package upgrades before applying them to production hosts.
- Use approved image sources and controlled image versions or digests.
- Restrict Docker daemon access; Docker group membership grants root-equivalent privileges on conventional Linux installations.
- Do not expose the Docker API without appropriate authentication and access controls.
- Publish only required container ports. Review Docker firewall behavior rather than relying solely on host firewall rules.
- Keep databases and internal services on private networks wherever possible.
- Do not commit credentials, private keys, tokens, or sensitive environment files.
- Configure log rotation, resource limits, health checks, backups, and monitoring as appropriate.
- Validate recovery procedures and schedule maintenance for disruptive changes.

> **Important:** Review every command before executing it on an existing production server. Package removal, daemon restarts, and cleanup commands can disrupt workloads or cause data loss. Back up important data and follow your organization's change management process.

<a name="toc-section-6"></a>

## Runbook Standards

When adding or updating an installation guide, include:

1. Purpose, target OS version, and prerequisites.
2. Installation commands and configuration examples.
3. Service and runtime verification steps.
4. Security and production considerations.
5. Troubleshooting, rollback guidance, and an installation checklist.
6. Official references and the last verification date.

Keep commands reproducible and separate OS-specific instructions. Clearly identify optional steps and commands that may interrupt running services. Use the modern `docker compose` syntax instead of the legacy `docker-compose` command for new guides.

<a name="toc-section-7"></a>

## Official References

- [Docker Documentation](https://docs.docker.com/)
- [Docker Engine Installation](https://docs.docker.com/engine/install/)
- [Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
- [Docker Linux Post-installation](https://docs.docker.com/engine/install/linux-postinstall/)
- [Docker Compose](https://docs.docker.com/compose/)
- [Docker Desktop on Windows](https://docs.docker.com/desktop/setup/install/windows-install/)
- [Docker Security](https://docs.docker.com/engine/security/)

<a name="toc-section-8"></a>

## Maintenance

| Field | Value |
| --- | --- |
| Document | Repository overview |
| Revision | 1.2 |
| Last updated | 2026-12-17 |
| Status | Living documentation |

Update the documentation index whenever a platform or version-specific guide is added, renamed, or removed. Record actual installation and verification results in the corresponding platform runbook.

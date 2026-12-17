![NGINX logo](../assets/project-logos/nginx.svg)

# NGINX Configuration & Operations

Reusable NGINX configuration guides for web serving, reverse proxying and application load balancing.

## မာတိကာ (Table of Contents)

- [Documentation](#toc-section-1)
- [Intended audience](#toc-section-2)
- [Operational workflow](#toc-section-3)
- [Security and reliability](#toc-section-4)
- [References](#toc-section-5)

<a name="toc-section-1"></a>

## Documentation


<img src="../assets/guide-diagrams/nginx-roles.svg" alt="NGINX deployment roles — illustrative reference" width="960" />

*Architecture / Workflow နမူနာပုံ — live deployment မဟုတ်ပါ။* [Official reference](https://nginx.org/en/docs/)

| Area | Guide | Purpose |
| :--- | :--- | :--- |
| Load balancing | [Load Balancer](./Load%20Balancer/Readme.md) | Distribute traffic across upstream services |
| Reverse proxy | [Reverse Proxy](./Reverse%20Proxy/Readme.md) | Route client requests to backend applications |
| Web serving | [Web Server](./Web%20Server/Readme.md) | Serve web content and configure virtual hosts |

<a name="toc-section-2"></a>

## Intended audience

Infrastructure engineers, DevOps engineers and application developers configuring NGINX in development or controlled enterprise environments.

<a name="toc-section-3"></a>

## Operational workflow

1. Adapt server names, upstreams, ports and certificate paths to your environment.
2. Back up existing configuration and review proposed changes.
3. Validate syntax with `sudo nginx -t`.
4. After approval, reload a systemd-managed installation with `sudo systemctl reload nginx`.
5. Verify HTTP responses, TLS, upstream reachability and error logs. If validation fails, restore and validate the previous configuration before reloading.

<a name="toc-section-4"></a>

## Security and reliability

Use trusted certificates, restrict upstream access, review forwarded headers and timeouts, and avoid exposing internal services unnecessarily. Never publish production hostnames, credentials or private keys.

These are configuration references; validate them for the NGINX version and deployment environment before production use.

<a name="toc-section-5"></a>

## References

- [NGINX documentation](https://nginx.org/en/docs/)

# Security Policy

## Supported versions

Only the latest chart version available from the repository index is kept
supported. Security fixes are shipped as a new chart version.

## Reporting a vulnerability

Please report vulnerabilities in this repository's code (chart templates,
values, CI workflows) privately via
[GitHub private vulnerability reporting](https://github.com/Wu-Wu/charts/security/advisories/new).
Do not open a public issue for security problems.

## Scope

Out of scope for this repository — report them to the respective upstream
projects instead:

- the CyberChef application itself and the `ghcr.io/gchq/cyberchef` image:
  [gchq/CyberChef/security](https://github.com/gchq/CyberChef/security)
- Kubernetes, Helm and third-party container images (e.g.
  `nginx/nginx-prometheus-exporter`).

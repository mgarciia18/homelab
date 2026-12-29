# 🏠 Homelab

[![Lint](https://github.com/mgarciia18/homelab/actions/workflows/lint.yml/badge.svg)](https://github.com/mgarciia18/homelab/actions/workflows/lint.yml)
![Proxmox VE](https://img.shields.io/badge/Proxmox%20VE-9.x-E57000?logo=proxmox&logoColor=white)
![Services](https://img.shields.io/badge/services-13-2dd4bf)
![License](https://img.shields.io/badge/license-MIT-blue)

My self-hosted homelab, documented as code: a single low-power Proxmox node running my day-to-day services, a segmented home network, backups and monitoring. Built to learn, to replace cloud services I used to pay for, and to practise what I study in cybersecurity.

> 🇪🇸 **En español:** mi homelab autoalojado documentado como código: un nodo Proxmox de bajo consumo con mis servicios del día a día, una red doméstica segmentada con VLANs, copias de seguridad y monitorización. Lo uso para aprender, sustituir servicios en la nube y practicar lo que estudio en ciberseguridad. ¡Las sugerencias y PRs son bienvenidas!

## Overview

```mermaid
flowchart LR
    ISP[ISP fibre router] --> R[Wi-Fi 6 router<br/>gateway + inter-VLAN]
    R --> SW[Managed switch<br/>802.1Q trunk]
    SW --> PVE[Proxmox VE node<br/>Intel N95 · 16 GB]
    SW --> AP[Wi-Fi / clients]
    PVE --> LXC[12 LXC containers]
    PVE --> VM[Home Assistant VM]
    PVE --> PBS[(Proxmox Backup Server)]
    PBS --> EXT[(External 1 TB SSD)]
    TS{{Tailscale}} -.-> PVE
```

## Services

| ID | Service | Type | Purpose | Status |
|---:|---|---|---|---|
| 100 | Home Assistant | VM | Smart home automation | ✅ Running |
| 101 | CasaOS | LXC | Legacy file manager (being phased out) | 🗄️ Legacy |
| 105 | Finanzas | LXC | Personal finance app | ✅ Running |
| 110 | Proxmox Backup Server | LXC | Deduplicated backups of every guest | ✅ Running |
| 111 | AdGuard Home | LXC | Network-wide DNS and ad blocking | ✅ Running |
| 112 | Syncthing | LXC | File sync between devices | ✅ Running |
| 114 | Immich | LXC | Photo and video library (Google Photos alternative) | ✅ Running |
| 115 | Nextcloud | LXC | Private cloud for files (iCloud alternative) | ✅ Running |
| 116 | Paperless-ngx | LXC | Scanned document management with OCR | 🛠️ Setting up |
| 117 | Vaultwarden | LXC | Password manager (Bitwarden-compatible) | 🛠️ Setting up |
| 118 | Actual Budget | LXC | Envelope budgeting | 🛠️ Setting up |
| 119 | n8n | LXC | Workflow automation | 🛠️ Setting up |
| 120 | Grafana | LXC | Dashboards and monitoring | ✅ Running |

Details for each service: [`docs/services.md`](docs/services.md).

## Documentation

| Topic | |
|---|---|
| 🧱 [Hardware](docs/hardware.md) | Node, storage and network gear |
| 🌐 [Network](docs/network.md) | VLAN design and firewall policy |
| 🖥️ [Proxmox](docs/proxmox.md) | Node setup, storage, ID and tag conventions |
| 📦 [Services](docs/services.md) | What runs where and why |
| 💾 [Backups](docs/backups.md) | PBS, retention and the 3-2-1 plan |
| 🔐 [Remote access](docs/remote-access.md) | Tailscale, no ports open to the Internet |
| 🛡️ [Security](docs/security.md) | Hardening checklist |
| 📈 [Monitoring](docs/monitoring.md) | Grafana and alerts to Telegram |

## Scripts

Small helpers I run on the Proxmox host. They are read-only unless stated otherwise.

| Script | What it does |
|---|---|
| [`pve-inventory.sh`](scripts/pve-inventory.sh) | Lists guests in Markdown by default. Use `./scripts/pve-inventory.sh --json` for a JSON array sorted by `vmid`, with `maxmem` and `maxdisk` in bytes and raw Proxmox types and tags. |
| [`lxc-update-all.sh`](scripts/lxc-update-all.sh) | Updates the packages of every running Debian/Ubuntu/Alpine container |
| [`check-backups.sh`](scripts/check-backups.sh) | Checks the last backup job and alerts to Telegram if it failed or is too old |

## Roadmap

- [ ] Finish setting up Paperless-ngx, Vaultwarden, Actual Budget and n8n
- [ ] Firewall rules between VLANs documented as a matrix
- [ ] Offsite copy of the PBS datastore (3-2-1)
- [ ] Grafana dashboards for the node and every container
- [ ] Retire CasaOS once its data is migrated
- [ ] Personal voice assistant ("Jarvis")

See the [open issues](https://github.com/mgarciia18/homelab/issues) — some are labelled `help wanted` if you want to contribute.

## Contributing

Ideas, corrections and PRs are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

> **Note:** all IP addresses in this repository are examples. No real addresses, hostnames, keys or credentials are published.

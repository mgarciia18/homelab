#!/usr/bin/env bash
# pve-inventory.sh — Markdown or JSON inventory of every guest on the Proxmox node.
# Read-only. Run on the Proxmox host as root (or a user with PVEAuditor).
#
#   ./pve-inventory.sh            # print to stdout
#   ./pve-inventory.sh > inventory.md
#   ./pve-inventory.sh --json > inventory.json
#
# Requires: pvesh (Proxmox), jq
set -euo pipefail

if (( $# > 1 )) || [[ $# == 1 && $1 != --json ]]; then
  echo "Usage: $0 [--json]" >&2
  exit 2
fi

command -v pvesh >/dev/null || { echo "pvesh not found: run this on a Proxmox host" >&2; exit 1; }
command -v jq    >/dev/null || { echo "jq not found: apt install jq" >&2; exit 1; }

human() { # bytes -> human readable
  numfmt --to=iec --suffix=B "${1:-0}" 2>/dev/null || echo "$1"
}

inventory() {
  pvesh get /cluster/resources --type vm --output-format json
}

if [[ ${1:-} == --json ]]; then
  inventory | jq 'sort_by(.vmid) | map({vmid, name, type, status, maxmem, maxdisk, tags})'
  exit 0
fi

echo "| ID | Name | Type | Status | RAM | Disk | Tags |"
echo "|---:|---|---|---|---:|---:|---|"

inventory |
  jq -r 'sort_by(.vmid)[] | [.vmid, .name, .type, .status, (.maxmem // 0), (.maxdisk // 0), (.tags // "")] | @tsv' |
  while IFS=$'\t' read -r id name type status mem disk tags; do
    [[ "$type" == "qemu" ]] && type="VM" || type="LXC"
    tags="${tags//;/, }"
    printf '| %s | %s | %s | %s | %s | %s | %s |\n' \
      "$id" "$name" "$type" "$status" "$(human "$mem")" "$(human "$disk")" "$tags"
  done

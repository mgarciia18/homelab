#!/usr/bin/env bash
# pve-inventory.sh — Markdown table of every guest on the Proxmox node.
# Read-only. Run on the Proxmox host as root (or a user with PVEAuditor).
#
#   ./pve-inventory.sh            # Markdown table to stdout
#   ./pve-inventory.sh > inventory.md
#   ./pve-inventory.sh --json     # JSON array to stdout
#
# Requires: pvesh (Proxmox), jq
set -euo pipefail

format="markdown"
case "${1:-}" in
  "") ;;
  --json) format="json" ;;
  -h|--help)
    echo "Usage: $0 [--json]"
    echo "  (no args)  Markdown table of every guest on the Proxmox node"
    echo "  --json     Same inventory as a JSON array"
    exit 0
    ;;
  *)
    echo "Unknown option: $1 (try --help)" >&2
    exit 2
    ;;
esac

command -v pvesh >/dev/null || { echo "pvesh not found: run this on a Proxmox host" >&2; exit 1; }
command -v jq    >/dev/null || { echo "jq not found: apt install jq" >&2; exit 1; }

human() { # bytes -> human readable
  numfmt --to=iec --suffix=B "${1:-0}" 2>/dev/null || echo "$1"
}

resources="$(pvesh get /cluster/resources --type vm --output-format json)"

if [[ "$format" == "json" ]]; then
  printf '%s' "$resources" | jq '
    sort_by(.vmid) | map({
      id: .vmid,
      name: .name,
      type: (if .type == "qemu" then "VM" else "LXC" end),
      status: .status,
      ram_bytes: (.maxmem // 0),
      disk_bytes: (.maxdisk // 0),
      tags: ((.tags // "") | if . == "" then [] else split(";") end)
    })'
  exit 0
fi

echo "| ID | Name | Type | Status | RAM | Disk | Tags |"
echo "|---:|---|---|---|---:|---:|---|"

printf '%s' "$resources" |
  jq -r 'sort_by(.vmid)[] | [.vmid, .name, .type, .status, (.maxmem // 0), (.maxdisk // 0), (.tags // "")] | @tsv' |
  while IFS=$'\t' read -r id name type status mem disk tags; do
    [[ "$type" == "qemu" ]] && type="VM" || type="LXC"
    tags="${tags//;/, }"
    printf '| %s | %s | %s | %s | %s | %s | %s |\n' \
      "$id" "$name" "$type" "$status" "$(human "$mem")" "$(human "$disk")" "$tags"
  done

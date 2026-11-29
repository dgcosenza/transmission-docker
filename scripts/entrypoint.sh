#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

CFG_DIR="/config"
if [ ! -w "${CFG_DIR}" ]; then
  if awk -v d="${CFG_DIR}" '$2 == d {f=1} END {exit !f}' /proc/mounts 2>/dev/null && [ "${ALLOW_EPHEMERAL_FALLBACK:-false}" != "true" ]; then
    echo "ERROR: Mounted volume ${CFG_DIR} is not writable by UID $(id -u):GID $(id -g)." >&2
    echo "Fix: run 'chown -R $(id -u):$(id -g) <host_config_dir>' or use Docker named volumes (or set ALLOW_EPHEMERAL_FALLBACK=true)." >&2
    exit 1
  fi
  echo "WARN: ${CFG_DIR} is not writable by uid $(id -u):$(id -g); using ephemeral /tmp/transmission-config." >&2
  CFG_DIR="/tmp/transmission-config"
  mkdir -p "${CFG_DIR}"
fi

DL_DIR="/downloads"
if [ ! -w "${DL_DIR}" ]; then
  DL_DIR="/tmp/transmission-downloads"
fi
mkdir -p "${DL_DIR}/complete" "${DL_DIR}/incomplete"

AUTH_PASS="${TR_PASS:-}"
if [ -n "${TR_PASS_FILE:-}" ] && [ -r "${TR_PASS_FILE}" ]; then
  AUTH_PASS="$(tr -d '\r\n' < "${TR_PASS_FILE}")"
elif [ -z "${AUTH_PASS}" ] && [ -r /run/secrets/transmission_password ]; then
  AUTH_PASS="$(tr -d '\r\n' < /run/secrets/transmission_password)"
fi

SETTINGS="${CFG_DIR}/settings.json"
if [ ! -f "${SETTINGS}" ]; then
  printf '{}\n' > "${SETTINGS}"
fi

AUTH_REQ="false"
if [ -n "${TR_USER:-}" ] && [ -n "${AUTH_PASS}" ]; then
  AUTH_REQ="true"
fi

jq \
  --arg dl "${DL_DIR}/complete" \
  --arg inc "${DL_DIR}/incomplete" \
  --argjson rpc "${RPCPORT:-9091}" \
  --argjson peer "${PEERPORT:-51413}" \
  --argjson auth "${AUTH_REQ}" \
  --arg usr "${TR_USER:-admin}" \
  --arg pwd "${AUTH_PASS}" \
  '. + {
    "download-dir": $dl,
    "incomplete-dir": $inc,
    "incomplete-dir-enabled": true,
    "rpc-enabled": true,
    "rpc-bind-address": "0.0.0.0",
    "rpc-port": $rpc,
    "rpc-whitelist-enabled": false,
    "rpc-host-whitelist-enabled": false,
    "rpc-authentication-required": $auth,
    "rpc-username": $usr,
    "peer-port": $peer
  } + (if $auth then {"rpc-password": $pwd} else {} end)' \
  "${SETTINGS}" > "${SETTINGS}.tmp" && mv -f "${SETTINGS}.tmp" "${SETTINGS}"

exec /usr/bin/transmission-daemon --foreground --config-dir "${CFG_DIR}" --log-level=info

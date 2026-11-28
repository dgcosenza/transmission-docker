#!/usr/bin/env bash
set -euo pipefail
PORT="${RPCPORT:-9091}"
CODE="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://127.0.0.1:${PORT}/transmission/web/" || true)"
case "${CODE}" in
  200|301|401|409) exit 0 ;;
  *) exit 1 ;;
esac

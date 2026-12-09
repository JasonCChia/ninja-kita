#!/bin/sh
set -eu
task_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
case "${1:-start}" in
  start)
    python3 "$task_dir/fetch_deps.py"
    python3 "$task_dir/patch_dmenter.py"
    python3 "$task_dir/prepare.py"
    docker compose -f "$task_dir/compose.yaml" up -d --build
    echo 'Open http://127.0.0.1:18100 — account: localninja / localninja'
    ;;
  stop) docker compose -f "$task_dir/compose.yaml" stop ;;
  status) docker compose -f "$task_dir/compose.yaml" ps ;;
  logs) docker compose -f "$task_dir/compose.yaml" logs --tail 60 ;;
  *) echo 'Usage: sh tools/local/local.sh [start|stop|status|logs]' >&2; exit 2 ;;
esac

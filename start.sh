#!/bin/bash
set -euo pipefail

follow=1
case "${1:-}" in
  -d|--detached) follow=0 ;;
  "" ) ;;
  * )
    echo "Usage: $0 [-d|--detached]"
    exit 2
    ;;
esac

# preserve C8Y_* environment variables
tmp=$(mktemp)
env | grep '^C8Y_' > "$tmp" || true

# run docker, mount working directory and forward environment variables
cid=""
cid=$(docker run -d --rm -v "${PWD}":"/work" -p 8888 --env-file $tmp jupyterlab)
port=$(docker port $cid 8888/tcp | cut -d: -f2)
short_id="${cid:0:12}"
name="$(docker inspect --format='{{.Name}}' "$cid")"
name="${name#/}"

echo "Jupyter Lab container '$name' ($short_id) running at :"
echo "   http://localhost:$port/lab"
echo ""

cleanup() {
	rm -f "$tmp"
}

stop() {
  echo
  echo "Stopping Jupyter Lab container '$name' ($short_id) ..."
  docker stop "$cid" >/dev/null 2>&1 || true
}

trap cleanup EXIT
trap stop INT TERM

if [[ "$follow" -eq 1 ]]; then
  echo "Following logs (Ctrl-C stops container)…"
  echo
  docker logs -f "$cid"
else
  echo "Container running in background. Stop with:"
  echo "  docker stop $short_id    or"
  echo "  docker stop $name"  
  echo
fi


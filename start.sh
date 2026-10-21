#!/bin/bash
set -euo pipefail

detached=0
follow=0
case "${1:-}" in
  -d|--detached) detached=1 ;;
  -f|--follow) follow=1 ;;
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
# using --mount syntax to fix regression bug with docker v4.35
# https://forums.docker.com/t/error-while-creating-mount-source-path-after-docker-desktop-update-to-v4-35/144676
cid=$(
  docker run -d --rm \
  --mount "type=bind,source=${PWD},target=/home/jupyter/work" \
  --mount "type=bind,source=${HOME}/.ssh,target=/home/jupyter/.ssh,readonly" \
  -p 8888 \
  --env-file $tmp \
  jupyterlab
)
port=$(docker port $cid 8888/tcp | cut -d: -f2)
short_id="${cid:0:12}"
name="$(docker inspect --format='{{.Name}}' "$cid")"
name="${name#/}"
token=""
for _ in $(seq 1 200); do
    token=$(docker logs "$cid" 2>&1 | grep -m1 token= | cut -d= -f2 || true)
    if [[ -n "$token" ]]; then
        break
    fi
    sleep 0.2
done

if [[ -z "$token" ]]; then
    echo "Unable to extract access token from docker logs. Existing."
	docker stop $cid
    exit 1
fi

echo "Jupyter Lab container '$name' ($short_id) running at :"
echo "   http://localhost:$port/lab?token=$token"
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
elif [[ "$detached" -eq 0 ]]; then
  echo "Ctrl-C stops container ..."
  echo
  docker wait "$cid" > /dev/null
else
  echo "Container running in background. Stop with:"
  echo "  docker stop $short_id    or"
  echo "  docker stop $name"
  echo
fi

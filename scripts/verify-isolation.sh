#!/usr/bin/env bash
set -euo pipefail

NETWORK="lab-net"

TARGET=${TARGET:-juice-shop}

case "$TARGET" in
  juice-shop)
    CONTAINER="lab-juice-shop"
    SERVICE="juice-shop"
    PORT=3000
    ;;
  nodegoat)
    CONTAINER="lab-nodegoat"
    SERVICE="nodegoat"
    PORT=4000
    ;;
  *)
    echo "Unknown TARGET: $TARGET" >&2
    exit 1
    ;;
esac

echo "==> [1] Checking Docker engine version..."
engine=$(docker version --format '{{.Server.Version}}')
echo "Docker engine: $engine"
major=${engine%%.*}

if [[ "$major" -lt 28 ]]; then
  echo "FAIL: Docker < 28.0.0 may expose localhost-published ports to the L2 segment" >&2
  exit 1
fi

echo "==> [2] Checking lab-net membership..."
docker network inspect "$NETWORK" --format '{{range .Containers}}{{.Name}}{{"\n"}}{{end}}'
echo "    (visually confirm the expected containers for the active lab profile are listed)"

echo "==> [3] Verifying $TARGET loopback binding..."
docker port "$CONTAINER" | grep "$PORT/tcp -> 127.0.0.1:$PORT" \
  || { echo "FAIL: $TARGET is not bound to 127.0.0.1:$PORT" >&2; exit 1; }

echo "==> [4] Verifying Kali -> $TARGET connectivity..."
lab_code=$(docker compose exec -T kali \
  bash -c "curl -s -L -o /dev/null -w '%{http_code}' http://$SERVICE:$PORT")

if [[ "$lab_code" != "200" ]]; then
  echo "FAIL: expected 200 from Kali, got '$lab_code'" >&2
  exit 1
fi

echo "==> [5] Verifying host loopback access to $TARGET..."
host_code=$(curl -s -L -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT")

if [[ "$host_code" != "200" ]]; then
  echo "FAIL: expected 200 from host, got '$host_code'" >&2
  exit 1
fi

echo "==> [6] Verifying egress is BLOCKED (failure here is the desired result)..."

set +e
docker compose exec -T kali \
  bash -c "curl -s --connect-timeout 5 -o /dev/null -w '%{http_code}' https://example.com"
egress_rc=$?
set -e

if [[ $egress_rc -eq 0 ]]; then
  echo "FAIL: Kali unexpectedly reached the internet" >&2
  exit 1
fi

echo
echo "OK: isolation model verified."
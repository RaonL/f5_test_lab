#!/usr/bin/env sh
set -eu

docker exec clab-ceos-lb-client curl -fsS http://10.10.20.2/health

hits="$(docker exec clab-ceos-lb-client sh -c 'for i in $(seq 1 8); do curl -fsS http://10.10.20.2/; echo; done')"
echo "$hits"
echo "$hits" | grep -q "Hello from Web1"
echo "$hits" | grep -q "Hello from Web2"

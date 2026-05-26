#!/usr/bin/env sh
set -eu

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

for file in \
  nginx_lb/nginx-lab.yml \
  ceos_lb/ceos-lb-lab.yml \
  nginx_apigw/apigw-lab.yml \
  nginx_lb/nginx-lb.conf \
  ceos_lb/nginx-lb.conf \
  nginx_apigw/apigw.conf
do
  [ -s "$file" ] || fail "$file is missing or empty"
done

if grep -R "image: .*latest" nginx_lb ceos_lb nginx_apigw; then
  fail "floating latest image tags are not allowed"
fi

if command -v docker >/dev/null 2>&1; then
  docker run --rm \
    -v "$PWD/nginx_lb/nginx-lb.conf:/etc/nginx/conf.d/default.conf:ro" \
    nginx:1.27-alpine nginx -t

  docker run --rm \
    -v "$PWD/ceos_lb/nginx-lb.conf:/etc/nginx/conf.d/default.conf:ro" \
    nginx:1.27-alpine nginx -t

  docker run --rm \
    --add-host clab-nginx-apigw-user-api:127.0.0.1 \
    --add-host clab-nginx-apigw-product-api:127.0.0.1 \
    --add-host clab-nginx-apigw-order-api:127.0.0.1 \
    -v "$PWD/nginx_apigw/apigw.conf:/etc/nginx/conf.d/default.conf:ro" \
    nginx:1.27-alpine nginx -t
else
  echo "WARN: docker not found; skipped nginx -t checks" >&2
fi

echo "Validation passed"

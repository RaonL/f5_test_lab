#!/usr/bin/env sh
set -eu

curl -fsS http://127.0.0.1:8080/health
curl -fsS http://127.0.0.1:8080/api/v1/users
curl -fsS http://127.0.0.1:8080/api/v1/users/1.html
curl -fsS http://127.0.0.1:8080/api/v1/products
curl -fsS http://127.0.0.1:8080/api/v1/orders

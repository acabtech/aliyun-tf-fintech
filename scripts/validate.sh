#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Go fmt check"
(cd "$ROOT/app" && test -z "$(gofmt -l .)")

echo "==> Go vet/build/test"
(cd "$ROOT/app" && go vet ./... && go build ./... && go test ./...)

echo "==> Terraform fmt check"
(cd "$ROOT/terraform" && terraform fmt -recursive -check)

echo "==> Terraform validate (prod, backend disabled)"
export ALICLOUD_ACCESS_KEY="${ALICLOUD_ACCESS_KEY:-dummy_validate_key}"
export ALICLOUD_SECRET_KEY="${ALICLOUD_SECRET_KEY:-dummy_validate_secret}"
(cd "$ROOT/terraform/envs/prod" && terraform init -backend=false -input=false >/dev/null && terraform validate)

echo "All checks passed."

#!/usr/bin/env bash
# One entry point for local and CI checks. Needs: terraform, checkov, and read access to the module repository.
# Modules are fetched by release tag, exactly as in real use. No cloud account is needed.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== terraform fmt"
terraform fmt -check -recursive

echo "== stack: init, validate, test"
terraform -chdir=stack init -backend=false -input=false >/dev/null
terraform -chdir=stack validate
terraform -chdir=stack test

for env in dev stage prod; do
  echo "== envs/$env: init, validate"
  terraform -chdir="envs/$env" init -backend=false -input=false >/dev/null
  terraform -chdir="envs/$env" validate
done

echo "== checkov on the stack and environments"
# CKV_TF_1 (modules pinned by commit hash) is skipped on purpose: this repo pins immutable release tags,
# protected by tag rules in the module repository. See docs/how-to-pull-a-module.md, "Tag or commit hash".
# The modules themselves are scanned in the module repository's own CI.
checkov -d stack --quiet --compact --framework terraform --skip-check CKV_TF_1
checkov -d envs --quiet --compact --framework terraform --skip-check CKV_TF_1

echo "ALL CHECKS PASSED"

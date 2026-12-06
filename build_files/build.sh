#!/usr/bin/bash
# Runs every numbered step in order. Each step is a standalone script.
set -euo pipefail

CTX=/ctx
export CTX

for step in "${CTX}"/build_files/steps/*.sh; do
    echo "::group::==> $(basename "${step}")"
    bash "${step}"
    echo "::endgroup::"
done

echo "==> Build finished"

#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the "Code with GitHub Copilot" Skills course.
#
# This repository has no application code or package manager: it is course
# documentation (README.md, .github/steps/*.md) plus the GitHub Actions
# workflows (.github/workflows/*.yml) that drive course progression.
#
# The one genuine developer check here is linting those workflows, so this
# script installs a pinned `actionlint` binary. Re-running is safe: it is a
# no-op once the pinned version is already present.
set -euo pipefail

ACTIONLINT_VERSION="1.7.12"
ACTIONLINT_SHA256="8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8"
INSTALL_DIR="/usr/local/bin"

log() { printf '[install] %s\n' "$*"; }

install_needed=1
if command -v actionlint >/dev/null 2>&1; then
  current="$(actionlint --version 2>/dev/null | head -1 | tr -d '[:space:]')" || current=""
  if [ "${current}" = "${ACTIONLINT_VERSION}" ]; then
    install_needed=0
    log "actionlint ${ACTIONLINT_VERSION} already installed at $(command -v actionlint)"
  fi
fi

if [ "${install_needed}" -eq 1 ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "${tmp}"' EXIT
  url="https://github.com/rhysd/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_linux_amd64.tar.gz"
  log "Downloading actionlint ${ACTIONLINT_VERSION}"
  curl -fsSL "${url}" -o "${tmp}/actionlint.tar.gz"
  log "Verifying checksum"
  echo "${ACTIONLINT_SHA256}  ${tmp}/actionlint.tar.gz" | sha256sum -c -
  tar -xzf "${tmp}/actionlint.tar.gz" -C "${tmp}" actionlint
  sudo install -m 0755 "${tmp}/actionlint" "${INSTALL_DIR}/actionlint"
  log "Installed actionlint $(actionlint --version | head -1) to ${INSTALL_DIR}/actionlint"
fi

log "Environment ready. Lint workflows with: actionlint"

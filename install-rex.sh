#!/usr/bin/env bash
#
# Install (or upgrade to latest) the Rex server — https://www.superlogical.com/rex
# — and start it, so the Rex Mac app can connect with ssh://HOST.
#
# Uses --tarball: it puts only the binary in /usr/local/bin. The default mode
# adds an apt repository, which a rebuilt workspace loses anyway.
#
# Coder workspaces have no systemd as PID 1, so `rex server install` cannot
# register a service. `rex server start` runs a detached server that lives until
# the workspace stops. A running server keeps its old version after an upgrade
# until it stops.

set -uo pipefail

INSTALL_URL="https://pkgs.superlogical.com/rex/install.sh"

function has_command() {
  command -v "$1" >/dev/null 2>&1
}

if ! has_command sudo || ! sudo -n true 2>/dev/null; then
  echo "Rex needs passwordless sudo to install into /usr/local/bin" >&2
  exit 1
fi

echo "Installing Rex"
if ! curl -fsSL "$INSTALL_URL" | sh -s -- --tarball; then
  echo "Failed to install Rex" >&2
  exit 1
fi

if ! rex server start; then
  echo "Failed to start the Rex server" >&2
  exit 1
fi

echo "$(rex version | head -n 1) is installed at $(command -v rex) and its server is running"

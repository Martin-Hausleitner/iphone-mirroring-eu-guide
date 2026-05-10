#!/usr/bin/env bash
# quick-enable.sh — Patch eligibility.plist + open iPhone Mirroring in one go.
#
# Designed for macOS 26.3 where the LaunchDaemon-based loop bypass fails with
# EPERM (Apple added a process-based sandbox policy). Interactive sudo from
# Terminal still has enough sandbox context to write the plist, so this script
# patches the plist and immediately opens the iPhone-Mirroring app, which
# caches the eligibility check at startup.
#
# Run this BEFORE every connect attempt — the patch is reverted by eligibilityd
# within seconds, so the app must read it during the brief window.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR_DIR="$SCRIPT_DIR/../vendor"
ENABLE_PY="$VENDOR_DIR/iphone-mirroring-eu-enabler/enable.py"

# Auto-clone the upstream Pauli1Go bypass if not present.
if [[ ! -f "$ENABLE_PY" ]]; then
  echo "[quick-enable] vendor enabler not found — cloning Pauli1Go/iphone-mirroring-eu-enabler"
  mkdir -p "$VENDOR_DIR"
  git clone https://github.com/Pauli1Go/iphone-mirroring-eu-enabler.git \
    "$VENDOR_DIR/iphone-mirroring-eu-enabler"
fi

echo "[quick-enable] applying plist patch (sudo will prompt for password)"
sudo /usr/bin/python3 "$ENABLE_PY"

echo "[quick-enable] opening iPhone Mirroring app — connect IMMEDIATELY"
open -a "iPhone Mirroring"

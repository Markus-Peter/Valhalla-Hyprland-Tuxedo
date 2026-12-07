#!/usr/bin/bash
# Audit: the same checks valhalla-doctor runs on a live system, minus the ones
# that need a running session. Covers what Omarchy needs to launch apps
# (uwsm-app, gtk-launch …), the commands its scripts use most, terminal,
# browser, keybindings, menu, dock and login screen.
#
# A failed check (✗) fails the build: an image where nothing opens must not
# ship. Warnings (!) don't.
set -uo pipefail

/usr/bin/valhalla-doctor --static
rc=$?
if ((rc > 0)); then
    echo "::error::valhalla-doctor --static: ${rc} failed check(s) – see the audit output above"
    exit 1
fi

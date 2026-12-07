#!/usr/bin/bash
# Audit: the same checks valhalla-doctor runs on a live system, minus the ones
# that need a running session. Reports what Omarchy refers to (terminal,
# browser, keybindings, menu, dock) that the image doesn't have, and whether
# Hyprland accepts Omarchy's config.
# Report-only for now; it becomes a hard gate once the report is clean.
set -uo pipefail

/usr/bin/valhalla-doctor --static
rc=$?
if ((rc > 0)); then
    echo "::warning::valhalla-doctor --static: ${rc} failed check(s) – see the audit output above"
fi
exit 0

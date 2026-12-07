#!/usr/bin/python3 -I
"""Omarchy's SSHD setup/removal use ufw; Valhalla has firewalld. Re-point
their firewall steps at valhalla-firewall (rate-limited SSH).

  firewall-patch.py <bin dir>   (normally /usr/bin)

Every edit must match exactly once, or the build stops.
"""
import sys
from pathlib import Path


def edit(path, old, new):
    text = path.read_text()
    if text.count(old) != 1:
        sys.exit(f"firewall-patch: {path.name}: expected text found {text.count(old)}x:\n{old}")
    path.write_text(text.replace(old, new))


bin_dir = Path(sys.argv[1])
edit(bin_dir / "omarchy-setup-security-sshd", '''open_firewall() {
  if omarchy-cmd-missing ufw; then
    echo "UFW is not installed; skipping firewall rule."
    return
  fi

  echo "Opening the SSH port in the firewall (rate limited against brute force)..."
  sudo ufw limit 22/tcp comment "omarchy-sshd" >/dev/null
  sudo ufw reload >/dev/null
}''', '''open_firewall() {
  # Valhalla: firewalld instead of ufw
  echo "Opening the SSH port in the firewall (rate limited against brute force)..."
  valhalla-firewall ssh open
}''')
edit(bin_dir / "omarchy-remove-security-sshd", '''if omarchy-cmd-present ufw; then
  echo "Removing standard SSH firewall rules..."
  sudo ufw --force delete limit 22/tcp >/dev/null
  sudo ufw --force delete allow 22/tcp >/dev/null
  sudo ufw --force delete allow ssh >/dev/null
  sudo ufw --force delete limit ssh >/dev/null
  sudo ufw --force delete allow to any app SSH >/dev/null
  sudo ufw --force delete limit to any app SSH >/dev/null
  sudo ufw reload >/dev/null
  echo "Standard SSH firewall rules removed. Review custom firewall rules separately."
fi''', '''# Valhalla: firewalld instead of ufw
echo "Closing the SSH port in the firewall..."
valhalla-firewall ssh close''')
print("firewall-patch: applied")

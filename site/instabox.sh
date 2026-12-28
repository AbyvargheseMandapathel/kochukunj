#!/bin/sh
# Set up KochuKunj on an Instabox machine in one go. Run it from your own computer:
#
#   npx instabox@latest exec kochukunj -- sh -lc "curl -fsSL https://kochukunj.com/instabox.sh | sh"
#
# On the machine it installs KochuKunj (the installer checks the download's SHA-256), keeps it running after
# you disconnect and after a restart, and checks that it answers. KochuKunj listens on the machine's own
# 127.0.0.1 only: open it from your computer with
#
#   npx instabox@latest port-forward kochukunj 8787:8787     then http://127.0.0.1:8787
#
# Guide: https://kochukunj.com/guides/instabox/
set -eu
REPO="${KOCHUKUNJ_REPO:-AbyvargheseMandapathel/kochukunj}"
say() { printf '\033[1m==>\033[0m %s\n' "$*"; }
up() { curl -fsS http://127.0.0.1:8787/api/agents >/dev/null 2>&1; }

say "Installing KochuKunj"
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/install.sh" | sh

# Keep the user service running with nobody signed in, and after the machine restarts.
sudo -n loginctl enable-linger "$(id -un)" 2>/dev/null || true

i=0
until up; do
  i=$((i + 1))
  if [ "$i" = 6 ]; then
    # No systemd user service here: start it in the background, and again at every boot.
    say "Starting KochuKunj in the background"
    nohup "$HOME/.local/bin/kochukunj" serve >"$HOME/kochukunj.log" 2>&1 &
    if command -v crontab >/dev/null 2>&1; then
      (crontab -l 2>/dev/null | grep -v 'kochukunj serve'; echo "@reboot \$HOME/.local/bin/kochukunj serve >>\$HOME/kochukunj.log 2>&1") | crontab - || true
    fi
  fi
  [ "$i" -ge 30 ] && { echo "KochuKunj did not start. See: journalctl --user -u kochukunj -n 50, or ~/kochukunj.log" >&2; exit 1; }
  sleep 1
done

cat <<'MSG'

  ✅ KochuKunj is running on this Instabox machine.

  Now, on YOUR computer, run:   npx instabox@latest port-forward kochukunj 8787:8787
  keep that window open, and open http://127.0.0.1:8787 in your browser.

MSG

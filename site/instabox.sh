#!/bin/sh
# Set up KochuKunj on an Instabox machine in one go. Run it from your own computer:
#
#   npx instabox@latest exec kochukunj -- sh -lc "curl -fsSL https://kochukunj.com/instabox.sh | sh"
#
# On the machine it installs KochuKunj (the installer checks the download's SHA-256), keeps it running after
# you disconnect and after a restart, and checks that it answers. KochuKunj listens on the machine's own
# 127.0.0.1 only, with no public address: you use it from the KochuKunj phone app.
#
# Guide: https://kochukunj.com/guides/instabox/
set -eu
REPO="${KOCHUKUNJ_REPO:-AbyvargheseMandapathel/kochukunj}"
say() { printf '\033[1m==>\033[0m %s\n' "$*"; }
up() { curl -fsS http://127.0.0.1:8787/api/agents >/dev/null 2>&1; }

say "Installing KochuKunj"
# Only the installer's progress lines: its closing notes are about the browser window, and this set-up uses the phone.
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/scripts/install.sh" -o "${TMPDIR:-/tmp}/kochukunj-install.sh"
sh "${TMPDIR:-/tmp}/kochukunj-install.sh" > "${TMPDIR:-/tmp}/kochukunj-install.log" 2>&1 || { cat "${TMPDIR:-/tmp}/kochukunj-install.log" >&2; exit 1; }
grep '==>' "${TMPDIR:-/tmp}/kochukunj-install.log" | grep -v 'to your PATH' || true
rm -f "${TMPDIR:-/tmp}/kochukunj-install.sh"

# So `kochukunj` works in a terminal on this machine.
for rc in "$HOME/.profile" "$HOME/.bashrc"; do
  grep -qs 'kochukunj: add ~/.local/bin' "$rc" || printf '\n# kochukunj: add ~/.local/bin to PATH\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
done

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

  Next, connect to it:   npx instabox@latest ssh kochukunj
  then add your AI key:  kochukunj key anthropic
  make an agent:         kochukunj agent --name Helper
  and pair your phone:   kochukunj signin --email you@example.com   then   kochukunj pair

MSG

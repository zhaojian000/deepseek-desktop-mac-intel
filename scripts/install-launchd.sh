#!/bin/zsh
# Install a daily per-user LaunchAgent that runs scripts/build-release.sh.
set -euo pipefail

REPO_DIR="${REPO_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
LABEL="com.zhaojian.dsh-intel-release"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
NODE_BIN_DIR="${NODE_BIN_DIR:-/Users/zhaojian/.nvm/versions/node/v24.22.2/bin}"

mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>$REPO_DIR/scripts/build-release.sh</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key><string>$HOME</string>
    <key>PATH</key><string>$NODE_BIN_DIR:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>StartInterval</key><integer>86400</integer>
  <key>RunAtLoad</key><false/>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/dsh-intel-release.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/dsh-intel-release.log</string>
</dict>
</plist>
EOF

chmod +x "$REPO_DIR/scripts/build-release.sh"
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
print -r -- "installed $PLIST (daily check)"

#!/usr/bin/env bash
set -euo pipefail

# Run on the EC2 instance, from the cloned repository:
#   sudo bash setup-ec2.sh

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CARD_FILE="$SCRIPT_DIR/index.html"
MUSIC_FILE="$SCRIPT_DIR/wedding-invite-song.mp3"
VIDEO_FILE="$SCRIPT_DIR/haveli-scroll.mp4"
POSTER_FILE="$SCRIPT_DIR/haveli-poster.jpg"

if [[ ! -f "$CARD_FILE" || ! -f "$MUSIC_FILE" || ! -f "$VIDEO_FILE" || ! -f "$POSTER_FILE" ]]; then
  echo "Keep index.html, the music, the film, and haveli-poster.jpg beside this script." >&2
  exit 2
fi

if command -v apt-get >/dev/null 2>&1; then
  apt-get update
  apt-get install -y nginx
  WEB_ROOT=/var/www/html
elif command -v dnf >/dev/null 2>&1; then
  dnf install -y nginx
  WEB_ROOT=/usr/share/nginx/html
else
  echo "Supported systems: Ubuntu and Amazon Linux 2023." >&2
  exit 1
fi

mkdir -p "$WEB_ROOT"
if [[ -f "$WEB_ROOT/index.html" ]]; then
  cp "$WEB_ROOT/index.html" "$WEB_ROOT/index.html.backup.$(date +%Y%m%d%H%M%S)"
fi
install -m 0644 "$CARD_FILE" "$WEB_ROOT/index.html"
install -m 0644 "$MUSIC_FILE" "$WEB_ROOT/wedding-invite-song.mp3"
install -m 0644 "$VIDEO_FILE" "$WEB_ROOT/haveli-scroll.mp4"
install -m 0644 "$POSTER_FILE" "$WEB_ROOT/haveli-poster.jpg"
nginx -t
systemctl enable --now nginx
systemctl reload nginx
curl -fsS http://127.0.0.1/ | grep -Fq 'Wedding Celebrations'
curl -fsSI -o /dev/null http://127.0.0.1/haveli-scroll.mp4
curl -fsSI -o /dev/null http://127.0.0.1/haveli-poster.jpg
echo "Wedding website is live. Open the EC2 public IP in a browser."

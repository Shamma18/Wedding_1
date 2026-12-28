#!/usr/bin/env bash
set -euo pipefail

# Usage: ./deploy-ec2.sh PUBLIC_IP /path/to/key.pem ubuntu
# For Amazon Linux 2023, use ec2-user instead of ubuntu.
if [[ $# -ne 3 ]]; then
  echo "Usage: $0 PUBLIC_IP /path/to/key.pem ubuntu|ec2-user" >&2
  exit 2
fi

EC2_HOST=$1
KEY_FILE=$2
EC2_USER=$3
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CARD_FILE="$SCRIPT_DIR/index.html"
MUSIC_FILE="$SCRIPT_DIR/wedding-invite-song.mp3"
VIDEO_FILE="$SCRIPT_DIR/haveli-scroll.mp4"
POSTER_FILE="$SCRIPT_DIR/haveli-poster.jpg"

if [[ ! -f "$CARD_FILE" || ! -f "$MUSIC_FILE" || ! -f "$VIDEO_FILE" || ! -f "$POSTER_FILE" || ! -f "$KEY_FILE" ]]; then
  echo "Keep this script beside index.html, the music, film, and haveli-poster.jpg, and provide an existing EC2 key file." >&2
  exit 2
fi

echo "Uploading the wedding card..."
scp -i "$KEY_FILE" -o IdentitiesOnly=yes "$CARD_FILE" "$MUSIC_FILE" "$VIDEO_FILE" "$POSTER_FILE" \
  "$EC2_USER@$EC2_HOST:/tmp/"

echo "Installing and configuring the web server..."
ssh -i "$KEY_FILE" -o IdentitiesOnly=yes "$EC2_USER@$EC2_HOST" 'bash -s' <<'REMOTE'
set -euo pipefail

if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y nginx
  WEB_ROOT=/var/www/html
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y nginx
  WEB_ROOT=/usr/share/nginx/html
else
  echo "This script supports Ubuntu and Amazon Linux 2023." >&2
  exit 1
fi

sudo mkdir -p "$WEB_ROOT"
if [[ -f "$WEB_ROOT/index.html" ]]; then
  sudo cp "$WEB_ROOT/index.html" "$WEB_ROOT/index.html.backup.$(date +%Y%m%d%H%M%S)"
fi
sudo install -m 0644 /tmp/index.html "$WEB_ROOT/index.html"
sudo install -m 0644 /tmp/wedding-invite-song.mp3 "$WEB_ROOT/wedding-invite-song.mp3"
sudo install -m 0644 /tmp/haveli-scroll.mp4 "$WEB_ROOT/haveli-scroll.mp4"
sudo install -m 0644 /tmp/haveli-poster.jpg "$WEB_ROOT/haveli-poster.jpg"
rm /tmp/index.html /tmp/wedding-invite-song.mp3 /tmp/haveli-scroll.mp4 /tmp/haveli-poster.jpg
sudo systemctl enable --now nginx
sudo nginx -t
curl -fsS http://127.0.0.1/ -o /tmp/wedding-serve-check.html
grep -Fq 'Shraddha &amp; Satyam' /tmp/wedding-serve-check.html
curl -fsSI -o /dev/null http://127.0.0.1/haveli-scroll.mp4
curl -fsSI -o /dev/null http://127.0.0.1/haveli-poster.jpg
rm /tmp/wedding-serve-check.html
echo "The wedding card is being served by Nginx."
REMOTE

echo "Open: http://$EC2_HOST/"

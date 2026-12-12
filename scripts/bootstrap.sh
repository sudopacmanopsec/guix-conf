#!/bin/sh
# Run as your normal user from anywhere. Authorizes keys, installs
# channels.scm and pulls. It does NOT reconfigure the system.
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
urls=$(tr '\n' ' ' < "$repo/substitute-urls.txt")

for k in "$repo"/keys/*.pub; do
    sudo guix archive --authorize < "$k"
done

mkdir -p "$HOME/.config/guix"
if [ -e "$HOME/.config/guix/channels.scm" ]; then
    cp "$HOME/.config/guix/channels.scm" "$HOME/.config/guix/channels.scm.bak"
fi
cp "$repo/channels.scm" "$HOME/.config/guix/channels.scm"

guix pull --substitute-urls="$urls"
echo "Done. Now run: hash guix    then follow step 4 in README.md"

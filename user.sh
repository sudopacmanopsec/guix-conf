#!/bin/sh
# Run once as your user after first boot: channels, zsh setup, fonts.
set -eu
repo=$(cd "$(dirname "$0")" && pwd)

mkdir -p ~/.config/guix
ln -sf "$repo/channels.scm" ~/.config/guix/channels.scm
guix pull

plugins="$HOME/.config/zsh/plugins"
mkdir -p "$plugins"
for r in zsh-users/zsh-completions zsh-users/zsh-history-substring-search \
         zsh-users/zsh-syntax-highlighting zsh-users/zsh-autosuggestions \
         junegunn/fzf; do
    d="$plugins/${r#*/}"
    [ -d "$d" ] || git clone --depth 1 "https://github.com/$r.git" "$d"
done

[ -f ~/.zshrc ] && cp ~/.zshrc ~/.zshrc.bak
cp "$repo/zshrc" ~/.zshrc
grep -qs no_nomatch ~/.zshenv || echo 'setopt no_nomatch' >> ~/.zshenv

for f in JetBrainsMono Iosevka; do
    d="$HOME/.local/share/fonts/${f}Nerd"
    mkdir -p "$d"
    wget -O "/tmp/$f.tar.xz" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$f.tar.xz"
    tar -xf "/tmp/$f.tar.xz" -C "$d"
done
guix shell fontconfig -- fc-cache -f
echo "Done. Open a new terminal."

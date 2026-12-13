setopt nomatch
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/go/bin" $path)

for p in "$HOME/.guix-profile" "$HOME/.config/guix/current"; do
  GUIX_PROFILE="$p"
  [ -f "$p/etc/profile" ] && . "$p/etc/profile"
done
unset GUIX_PROFILE p

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

export EDITOR=nvim VISUAL=nvim PAGER=less

alias aa='guix install'
alias ar='guix remove'
alias ff='fastfetch'
alias szsh='source ~/.zshrc'
alias cl='clear'
alias rebuild='sudo ~/.config/guix/current/bin/guix system reconfigure /etc/guix-conf/config.scm'

PROMPT='%F{white}%m:%f%F{248}%~%f%F{white}%(!.#.$)%f '

plug="$HOME/.config/zsh/plugins"
fpath=("$plug/zsh-completions/src" $fpath)
autoload -Uz compinit && compinit

source "$plug/fzf/shell/key-bindings.zsh"
source "$plug/fzf/shell/completion.zsh"
source "$plug/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$plug/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
source "$plug/zsh-history-substring-search/zsh-history-substring-search.zsh"
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down

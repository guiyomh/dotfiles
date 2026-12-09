if status is-interactive
    # Commands to run in interactive sessions can go here
end
eval "$(/opt/homebrew/bin/brew shellenv)"
starship init fish | source

# fnm (Node version manager) — auto-switches Node on cd into a dir with .nvmrc/.node-version
fnm env --use-on-cd --shell fish | source

alias ls="eza"
alias ll="eza -l"
alias la="eza -la"

set -x EDITOR nvim

# Github
set -x GH_EDITOR nvim

# devfactory
set -x DEVFACTORY_PATH /Users/guillaume/workspace/ornikar/devfactory
set -x ONK_PATH /Users/guillaume/workspace/ornikar/onk
# end devfactory

# pnpm
set -gx PNPM_HOME "/Users/guillaume/Library/pnpm"
if not string match -q -- "$PNPM_HOME" $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

# rust
source "$HOME/.cargo/env.fish"
# end rust

# GPG #
set -x GPG_TTY (tty)
# end GPG#

# neofetch
# keep this at the end of the file
# neofetch
# end neofetch

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :

# Added by Antigravity
fish_add_path /Users/guillaume/.antigravity/antigravity/bin
status --is-interactive; and rbenv init - fish | source

# tabtab source for packages
# uninstall by removing these lines
[ -f ~/.config/tabtab/fish/__tabtab.fish ]; and . ~/.config/tabtab/fish/__tabtab.fish; or true

# zoxide — smarter cd; --cmd z keeps the familiar `z` / `zi` commands
zoxide init fish --cmd z | source

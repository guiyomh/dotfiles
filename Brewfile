# Brewfile — install everything with: brew bundle --file=~/workspace/perso/dotfiles/Brewfile
# Keep only what you install on purpose: dependencies are pulled in automatically.

# --- Taps -------------------------------------------------------------------
# tap "dagger/tap"   # no formula installed from this tap
# tap "ddev/ddev"   # no formula installed from this tap
# tap "derailed/k9s"   # no formula installed from this tap
# tap "mobile-dev-inc/tap"   # no formula installed from this tap
tap "openclaw/tap"
tap "ornikar/devfactory", "git@github.com:ornikar/homebrew-devfactory"
# tap "steipete/tap"   # no formula installed from this tap
tap "supabase/tap"
# tap "scale-flow/tap", "https://github.com/Scale-Flow/homebrew-tap"   # trello-cli

# --- Shell & terminal -------------------------------------------------------
brew "fish"
brew "starship"
brew "eza"
brew "fzf"
brew "fd"
brew "ripgrep"
brew "bat"
brew "zoxide"
brew "tmux"
brew "btop"
brew "htop"
brew "jq"
brew "mdcat"
brew "wget"
brew "sevenzip"
cask "ghostty"
cask "font-symbols-only-nerd-font"

# --- Editors ----------------------------------------------------------------
brew "neovim"
brew "luarocks"          # LazyVim / mason
brew "yazi"
brew "poppler"           # yazi PDF previews
brew "ffmpegthumbnailer" # yazi video previews
brew "imagemagick"

# --- Git --------------------------------------------------------------------
brew "git"
brew "git-delta"
brew "gh"
brew "lazygit"
brew "cocogitto"
# Commits are now signed with SSH: GPG is no longer needed for git.
# brew "gnupg"
# brew "pinentry-mac"

# --- Languages & toolchains -------------------------------------------------
brew "go"                # currently installed outside Homebrew (/usr/local/go)
brew "fnm"
brew "pnpm"              # currently installed outside Homebrew (/usr/local/bin)
brew "deno"
brew "rbenv"
brew "openjdk@17"
brew "pipx"
brew "uv"
brew "lua"
cask "dotnet-sdk"
# Rust: install with rustup (https://rustup.rs), Fish sources ~/.cargo/env.fish

# --- Infra, cloud & containers ----------------------------------------------
brew "kubernetes-cli"
brew "helm"
brew "k9s"               # installed (0.32.5) but missing from `brew bundle dump`
brew "devspace"
brew "terraform"
brew "go-task"
brew "supabase/tap/supabase", trusted: true
cask "gcloud-cli"
cask "kiri"              # container runtime (Docker images in a Linux VM), replaces OrbStack

# --- Databases --------------------------------------------------------------
brew "libpq", link: true # psql
brew "mysql-client@8.4", link: true # mysql 8.4 LTS, keg-only so link it onto PATH
brew "redis"
brew "sqlfluff"

# --- Mobile -----------------------------------------------------------------
brew "fastlane"

# --- Media & misc -----------------------------------------------------------
brew "ffmpeg"            # audio/video; also used by yazi previews
brew "hugo"
brew "rustscan"
brew "openclaw/tap/gogcli", trusted: true
# brew "scale-flow/tap/trello-cli", trusted: true
cask "macfuse"
cask "monitorcontrol"
cask "raycast"           # launcher, replaces Spotlight

# --- Go tools (need `go`) ---------------------------------------------------
go "github.com/mrsombre/codingame-golang-merger/cmd/cgmerge"
go "github.com/spf13/cobra-cli"
go "github.com/go-delve/delve/cmd/dlv"

# --- Other package managers -------------------------------------------------
krew "ctx"
krew "krew"
krew "ns"
npm "@todoist/cli"

# VS Code extensions (88) are left out; add them back if VS Code Settings Sync doesn't cover them.

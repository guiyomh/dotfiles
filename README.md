# dotfiles

Personal macOS (Apple Silicon) configuration files, managed with plain symlinks.

The repo mirrors the layout of `$HOME`, so each tracked path is symlinked back into
its expected location (`~/.config/*` and `~/.gitconfig`).

## Contents

| Path                       | Tool      | Notes                                                              |
| -------------------------- | --------- | ------------------------------------------------------------------ |
| `.config/fish/`            | Fish      | Shell config, completions, functions, `fisher` plugins             |
| `.config/nvim/`            | Neovim    | [LazyVim](https://www.lazyvim.org/)-based setup                    |
| `.config/ghostty/`         | Ghostty   | Primary terminal (font, opacity/blur, keybinds)                    |
| `.config/kitty/`           | Kitty     | Secondary terminal (cyberdream transparent theme)                  |
| `.config/starship.toml`    | Starship  | Prompt                                                             |
| `.gitconfig`               | Git       | Global git config (SSH signing, aliases, URL rewrites)             |
| `.gitconfig-perso`         | Git       | Personal identity, included for repos under `~/workspace/perso/`   |
| `bin/`                     | Scripts   | Personal executables, symlinked onto `$PATH`                       |

## Prerequisites

Install [Homebrew](https://brew.sh/), then the tools used by these configs:

```sh
brew install fish starship neovim eza fzf fnm zoxide
brew install --cask ghostty kitty
```

Optional, referenced by the Fish config when present: `rbenv`, `rustup`, `pnpm`,
[OrbStack](https://orbstack.dev/).

The `transcript` script (see `bin/`) additionally needs `ffmpeg` and `whisper-cpp`:

```sh
brew install ffmpeg whisper-cpp
```

Set Fish as the default shell:

```sh
echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
chsh -s /opt/homebrew/bin/fish
```

## Installation

Clone the repo (the examples assume `~/workspace/perso/dotfiles`, adjust if needed):

```sh
git clone <repo-url> ~/workspace/perso/dotfiles
cd ~/workspace/perso/dotfiles
```

Symlink each config into place. Back up anything you already have at these paths first.

```sh
DOTFILES="$HOME/workspace/perso/dotfiles"

mkdir -p ~/.config

ln -sfn "$DOTFILES/.config/fish"          ~/.config/fish
ln -sfn "$DOTFILES/.config/nvim"          ~/.config/nvim
ln -sfn "$DOTFILES/.config/ghostty"       ~/.config/ghostty
ln -sfn "$DOTFILES/.config/kitty"         ~/.config/kitty
ln -sf  "$DOTFILES/.config/starship.toml" ~/.config/starship.toml
ln -sf  "$DOTFILES/.gitconfig"            ~/.gitconfig
ln -sf  "$DOTFILES/.gitconfig-perso"      ~/.gitconfig-perso
```

> `ln -sfn` replaces an existing symlinked directory cleanly instead of nesting the
> link inside it. Run it only after confirming the target isn't a real directory you
> want to keep.

### Fish plugins

Plugins are declared in `.config/fish/fish_plugins` and managed by
[fisher](https://github.com/jorgebucaran/fisher). After linking the Fish config,
open a new shell and run:

```sh
fisher update
```

This installs `patrickf1/fzf.fish`. Directory jumping (`z`, `zi`) comes from
[zoxide](https://github.com/ajeetdsouza/zoxide), initialised in `config.fish`.

### Neovim

LazyVim bootstraps itself on first launch — just open `nvim` and let it sync plugins.

### Scripts (`bin/`)

Executables in `bin/` are exposed on `$PATH` via symlinks in `~/.local/bin` (already
on `$PATH` through `fish_user_paths`):

```sh
mkdir -p ~/.local/bin
ln -sfn "$DOTFILES/bin/transcript.sh" ~/.local/bin/transcript
```

`transcript` extracts audio from a file and transcribes it to French text with
whisper.cpp. Requires `ffmpeg` and `whisper-cpp` (see Prerequisites). Run
`transcript` with no arguments for usage.

## Secrets

Local secrets are kept out of version control. `.config/fish/conf.d/credentials.fish`
is gitignored; create it locally for any private environment variables, e.g.:

```fish
set -gx SOME_TOKEN "..."
```

Don't use `set -Ux` for secrets: universal variables land in
`.config/fish/fish_variables`, which is machine-specific and gitignored but easy to leak.

## Git signing

Commits are signed with SSH (`gpg.format = ssh`) using `~/.ssh/id_ed25519.pub`; the same
key is used for GitHub authentication. Nothing GPG-related needs migrating.

- The global identity is the work email.
- Repos under `~/workspace/perso/` pick up the personal email from `.gitconfig-perso`
  through an `includeIf`, so no per-repo `git config --local` is needed.

On a new machine, set up SSH **before** symlinking `.gitconfig` (it rewrites
`https://github.com/` to SSH, so HTTPS clones fail without a key):

```sh
ssh-keygen -t ed25519 -C "you@example.com"
gh ssh-key add ~/.ssh/id_ed25519.pub --type authentication --title "<machine>"
gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title "<machine>"
```

To verify signatures locally (`git log --show-signature`), list the key for both emails
in `~/.ssh/allowed_signers`:

```sh
k=$(cut -d' ' -f1,2 ~/.ssh/id_ed25519.pub)
printf '%s %s\n' work@example.com "$k" personal@example.com "$k" > ~/.ssh/allowed_signers
```

`gh` may ask for extra scopes first:
`gh auth refresh -s admin:public_key,admin:ssh_signing_key`.

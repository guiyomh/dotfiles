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
| `.config/starship.toml`    | Starship  | Prompt                                                             |
| `.gitconfig`               | Git       | Global git config (SSH signing, aliases, URL rewrites)             |
| `.gitconfig-perso`         | Git       | Personal identity, included for repos under `~/workspace/perso/`   |

## Prerequisites

Install [Homebrew](https://brew.sh/), set up your SSH key (see [Git signing](#git-signing):
the `ornikar/devfactory` tap is cloned over SSH), then install everything from the
`Brewfile`:

```sh
brew bundle --file="$HOME/workspace/perso/dotfiles/Brewfile"
```

Not covered by the Brewfile:

- Rust: install with [rustup](https://rustup.rs); Fish sources `~/.cargo/env.fish`.
- Node: the `npm` entries need a Node version first (`fnm install --lts`), so re-run
  `brew bundle` afterwards.
- [Kiri](https://runkiri.com/) (container runtime): run `kiri setup` once; it adds
  `conf.d/kiri.fish`, which provides `docker` on the `PATH`.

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

### New machine: SSH key

Set up SSH **before** symlinking `.gitconfig` (it rewrites `https://github.com/` to SSH,
so HTTPS clones fail without a key).

Rules of thumb:

- **One key per machine.** Never copy the key from the old Mac: if a machine is lost,
  only its key needs revoking.
- **Always a passphrase.** The macOS keychain remembers it, so you type it once.
- Keep the `~/.ssh/id_ed25519` name: `.gitconfig` points at it for signing.

1. Generate the key (`-a 100` hardens the passphrase against brute force if the file
   leaks):

   ```sh
   ssh-keygen -t ed25519 -a 100 -C "<you>@<machine>" -f ~/.ssh/id_ed25519
   ```

2. Let the agent load it from the keychain. In `~/.ssh/config`:

   ```
   Host *
     AddKeysToAgent yes
     UseKeychain yes
     IdentityFile ~/.ssh/id_ed25519
   ```

   Then store the passphrase:

   ```sh
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

   `UseKeychain` only works with Apple's OpenSSH: check that `which ssh` is `/usr/bin/ssh`,
   not a Homebrew build.

3. Register the key on GitHub **twice**, once as an authentication key and once as a
   signing key. On a fresh Mac nothing is installed yet, so do it by hand:

   ```sh
   pbcopy < ~/.ssh/id_ed25519.pub
   ```

   Then on <https://github.com/settings/ssh/new>:
   - Title `<machine>`, Key type **Authentication Key**, paste, *Add SSH key*;
   - open the page again: same title, Key type **Signing Key**, paste, *Add SSH key*.

   Later, with `gh` installed, the same can be done with
   `gh ssh-key add ~/.ssh/id_ed25519.pub --type authentication|signing --title "<machine>"`
   (it may first need `gh auth refresh -s admin:public_key,admin:ssh_signing_key`).

4. To verify signatures locally (`git log --show-signature`), list the key for both
   emails in `~/.ssh/allowed_signers`:

   ```sh
   k=$(cut -d' ' -f1,2 ~/.ssh/id_ed25519.pub)
   printf '%s %s\n' work@example.com "$k" personal@example.com "$k" > ~/.ssh/allowed_signers
   ```

5. Check it works:

   ```sh
   ssh -T git@github.com
   ```

   The first connection asks to trust GitHub's host key: compare the fingerprint with
   the ones GitHub publishes in its docs ("GitHub's SSH key fingerprints") before
   answering `yes`. You can now clone this repo over SSH and follow
   [Installation](#installation). Once `.gitconfig` is linked, check signing in any repo:

   ```sh
   git commit --allow-empty -m "test signing" && git log --show-signature -1
   ```

6. Once the old machine is retired, delete its keys on
   <https://github.com/settings/keys>.

Stronger, non-exportable alternatives exist: a Secure Enclave key (Secretive or
1Password, Touch ID on every use) or a FIDO2 key (`ed25519-sk` on a YubiKey). The
Secure Enclave one is ECDSA P-256 served by an agent, so `user.signingkey` and the
SSH `IdentityAgent` would need adapting.

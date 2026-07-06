# mac-setup

Nix-darwin flake to configure a new MacBook from scratch.

---

## Prerequisites

Do these in order — skipping any step will cause the setup to fail.

**1. Install Homebrew**

Homebrew must exist before the flake runs, because the flake manages Homebrew packages.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Follow the instructions at the end of the installer to add Homebrew to your PATH.

**2. Install Nix**

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Restart your terminal after this so `nix` is on your PATH.

**3. Check your Mac username**

The flake is configured for the username `mmarchesi`. Check yours:

```sh
whoami
```

If it is different, open `flake.nix` and replace every occurrence of `mmarchesi` with your actual username before pushing.

---

## Before pushing this repo

From the machine where you cloned this repo, generate and commit the lock file. This pins all dependency versions so the bootstrap command on a new Mac gets predictable results:

```sh
cd mac-setup
nix flake lock
git add flake.lock && git commit -m "lock flake inputs"
git push
```

---

## Apply

NOTE: the name 'gardner' must be substituted with the actual hostname of the device inside nix flake.

```sh
nix run github:nix-darwin/nix-darwin -- switch --flake github:marchesi-m/mac-setup#gardner
```

This installs all Nix packages, Homebrew casks, and writes dotfiles. It will ask for your password. Takes a few minutes.

---

## What's in this repo

| File | What it does |
|---|---|
| `flake.nix` | System packages, macOS defaults, Homebrew, user setup |
| `zshrc` | Shell config, PATH, tool initialisations |
| `starship.toml` | Terminal prompt theme |
| `aerospace.toml` | Window manager keybindings and workspace rules |

---

## After applying — manual steps

These cannot be automated. Do them once after the flake runs.

**System settings**

- **Caps Lock → Control** — the flake sets this, but verify it stuck: System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys → set Caps Lock Key to Control
- **Keyboard languages** — System Settings > Keyboard > Text Input > Edit → add Italian, Spanish, or any other layouts you need

**Apps to install manually** (not available via Nix or Homebrew)

- **DuckDuckGo browser** — App Store version lacks password manager integration; download from the website instead
- **Loom** — download desktop app from loom.com
- **Claude Code** — `curl -fsSL https://claude.ai/install.sh | bash`

**Private files to restore**

These are not in this repo. Copy them from a backup or recreate them.

| File | Notes |
|---|---|
| `~/.ssh/` | Private keys + `config` file with host aliases |
| `~/.gitconfig` | Name, email, signing key, aliases |
| `~/.gnupg/` | GPG keys, if used for commit signing |
| Restic credentials | `RESTIC_REPOSITORY`, `RESTIC_PASSWORD`, cloud keys |

---

## Updating

To add or remove a package, edit `flake.nix`:

- **Nix package** — add/remove a line in `environment.systemPackages`
- **Homebrew cask** (GUI apps) — add/remove a line in `homebrew.casks`
- **Homebrew formula** (CLI tools) — add/remove a line in `homebrew.brews`
- **Mac App Store app** — add/remove a line in `homebrew.masApps` (value is the numeric App Store ID)

Then apply:

```sh
darwin-rebuild switch --flake github:marchesi-m/mac-setup#gardner
```

Or locally if you have cloned the repo:

```sh
darwin-rebuild switch --flake .#gardner
```

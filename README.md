# dotfiles

My personal dotfiles used primarily in devcontainers and codespaces

## systemd user services

### brew auto-update

Timer is installed but not enabled by default.

- enable/start timer: `systemctl --user enable --now brew-update.timer`
- start once: `systemctl --user start brew-update.service`
- schedule: 02:00 UTC (09:00 Bangkok)

### opencode

Service is installed but disabled by default: OpenChamber (`openchamber.service`) starts and manages the OpenCode
server itself. Do not enable both. A second `opencode serve` duplicates every project's MCP servers, and
`openchamber.service` deliberately does not depend on `opencode.service`.

- check OpenChamber: `systemctl --user status openchamber.service`
- standalone server instead of OpenChamber (stop OpenChamber first): `systemctl --user enable --now opencode.service`

The global OpenCode configuration ships the `docs-update` and `feature-docs` skills (`dot_config/opencode/skills/`). Global plugins would live in `dot_config/opencode/exact_plugins/`; none are installed at the moment, and the npm plugins are listed in `opencode.jsonc`.

## SSH commit signing with GPG Agent

```sh
identity="$(git config --global user.email)"

mkdir -p ~/.ssh ~/.config/git
gpg --export-ssh-key "$identity" > ~/.ssh/git-signing-key.pub
{
  printf '%s ' "$identity"
  cat ~/.ssh/git-signing-key.pub
} > ~/.config/git/allowed_signers
chmod 600 ~/.ssh/git-signing-key.pub
chmod 600 ~/.config/git/allowed_signers

git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/git-signing-key.pub
git config --global commit.gpgsign true
git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
```

```sh
ssh-keygen -lf ~/.ssh/git-signing-key.pub
ssh-add -l
git show --show-signature --no-patch HEAD
```

### oo7 (Secret Service)

Service is installed but not enabled by default. It provides the D-Bus Secret
Service API (`org.freedesktop.secrets`) as a headless replacement for
gnome-keyring.

- enable/start service: `systemctl --user enable --now oo7-daemon.service`
- check status: `systemctl --user status oo7-daemon.service`

The `login` keyring starts **locked** on every daemon start and must be unlocked
before secrets can be read.

**Manual unlock** — the daemon reads the login password only at startup (there is
no "unlock a running daemon" command), so unlock by providing it on restart:

```sh
# Option A — foreground unlocked daemon (simplest):
printf 'your-password' | oo7-daemon --login --replace   # Ctrl-C to stop

# Option B — keep the systemd service as the daemon:
systemctl --user stop oo7-daemon.service
printf 'your-password' | oo7-daemon-login &             # helper listens (120s)
systemctl --user start oo7-daemon.service               # daemon connects → unlocks
```

**Auto-unlock on a server** (zero interaction, TPM-bound, systemd ≥ 258):

```sh
systemd-ask-password -n | systemd-creds encrypt --user \
  --name=oo7.keyring-encryption-password - \
  ~/.config/credstore.encrypted/oo7.keyring-encryption-password
```

Store / retrieve secrets:

```sh
printf 'secret' | oo7-cli store "Label" key=value
oo7-cli lookup key=value
oo7-cli list
```

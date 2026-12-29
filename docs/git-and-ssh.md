# Git and SSH

One SSH key, `~/.ssh/id_ed25519_git`, both authenticates to GitHub and signs
commits and tags. The configs are the same on both OSes; only how the key
reaches the SSH agent differs.

## Files

| Source | Target | OS |
| --- | --- | --- |
| `dot_config/git/config.tmpl` | `~/.config/git/config` | all |
| `dot_config/git/ignore` | `~/.config/git/ignore` | all |
| `dot_config/git/allowed_signers.tmpl` | `~/.config/git/allowed_signers` | all |
| `dot_config/git/dotfiles-repo` | `~/.config/git/dotfiles-repo` | all |
| `private_dot_ssh/private_config` | `~/.ssh/config` (mode 600, in a 700 directory) | all |
| `run_onchange_after_arch-ssh-agent.sh.tmpl` | runs once, then when it changes | Arch |

Keys themselves are never in the repo.

## Git config

`~/.config/git/config` is git's XDG location, which git reads alongside
`~/.gitconfig`[^gitconfig]. Every path in it starts with `~`, which git
expands, so the same file works on both OSes. It is a template only for the
email.

| Setting | Value |
| --- | --- |
| `init.defaultBranch` | `main` |
| `user.name`, `user.email` | GitHub account; `gitEmail` from chezmoi data, or GitHub's no-reply address |
| `user.signingkey` | `~/.ssh/id_ed25519_git.pub` |
| `gpg.format` | `ssh`: sign with the SSH key, no GPG |
| `gpg.ssh.allowedSignersFile` | `~/.config/git/allowed_signers` |
| `commit.gpgsign`, `tag.gpgsign` | `true`: every commit and tag is signed |
| `pull.rebase` | `true` |

Don't keep a `~/.gitconfig` as well. git reads both, and `~/.gitconfig`
wins where they overlap, so a stale one silently overrides this file.

**`gitEmail`** goes in `~/.config/chezmoi/chezmoi.toml` under `[data]`. The
address ends up in every commit, and in a public repo anyone can read it.
GitHub's no-reply address still links commits to the account[^noreply].

**`allowed_signers`** maps the email to the public key, so `git log
--show-signature` and `git verify-commit` can check signatures locally[^ssh-sign].
Update it whenever the signing key changes, or old and new commits stop
verifying. It lists `gitEmail` and the no-reply address, so commits made under
either one verify. A third, older address shows as unverified locally; GitHub's
own check isn't affected.

**`ignore`** is the global ignore file. It keeps Claude Code's local files
(`.claude/settings.local.json` and `.claude/.cc-writes/`) out of every repo.

## Secret scan

This repo is public ([ADR 0011](adr/0011-one-public-repo.md)), so
`.githooks/pre-commit` runs gitleaks on the staged changes and stops a commit
that contains a secret. `.gitleaks.toml` adds rules for private IP addresses,
Tailscale names and personal email addresses.

`~/.config/git/config` turns the hook on in any clone whose remote is this
repo, by including `dotfiles-repo` (`includeIf "hasconfig:remote.*.url:…"`, git
2.36 or later). Nothing needs setting up per clone. If gitleaks isn't
installed, the commit is refused.

For a false alarm, end the line with `gitleaks:allow` in a comment. The
`Secrets` workflow scans again on GitHub, in case a commit was made without
the hook.

## SSH config

```
Host github.com      → user git, IdentityFile ~/.ssh/id_ed25519_git, IdentitiesOnly yes
Host *               → UseKeychain yes (macOS), AddKeysToAgent yes
```

- `IdentitiesOnly` makes SSH offer only the Git key to GitHub, not every key
  in the agent.
- `UseKeychain` is a macOS-only option. `IgnoreUnknown UseKeychain` stops
  Linux SSH from rejecting it, which is what lets one file serve both OSes.
- `AddKeysToAgent` adds a key to the agent the first time SSH uses it.

## Getting the key into the agent

Signing a commit needs the key in the agent. SSH adds it on first use, but a
commit can come before any SSH connection, so each OS loads it earlier.

**macOS.** The Keychain holds the passphrase. `~/.zprofile` runs
`ssh-add --apple-load-keychain` at login, in the background. To store a new
key's passphrase in the Keychain once: `ssh-add --apple-use-keychain
~/.ssh/id_ed25519_git` (trained knowledge).

**Arch.** The `arch-ssh-agent` script enables Arch's systemd user socket,
`ssh-agent.socket`, which the `openssh` package ships. `~/.zshenv` points
`SSH_AUTH_SOCK` at it unless an agent was forwarded over SSH, so every shell
and desktop app shares one agent. After the first apply, in a terminal that
was already open:

```sh
source ~/.config/zsh/arch.zsh
ssh-add ~/.ssh/id_ed25519_git
```

You unlock the key once per agent lifetime, usually until logout or reboot.

## Changing things

- **New signing key**: update `user.signingkey` if the path changes, add the
  new public key to `allowed_signers` (keep the old line so old commits still
  verify), and add the public key to GitHub as a signing key.
- **New SSH host**: add a `Host` block above `Host *` in
  `private_dot_ssh/private_config`. SSH uses the first value it finds for
  each option, so specific hosts go first.

[^noreply]: GitHub Docs, "Setting your commit email address", <https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address>.
[^gitconfig]: git docs, `git-config`, FILES, <https://git-scm.com/docs/git-config#FILES> (from trained knowledge, not checked in this session).
[^ssh-sign]: git docs, `gpg.ssh.allowedSignersFile`, <https://git-scm.com/docs/git-config#Documentation/git-config.txt-gpgsshallowedSignersFile> (from trained knowledge, not checked in this session).

## Sources

- git-config: <https://git-scm.com/docs/git-config>
- gitleaks: <https://github.com/gitleaks/gitleaks>
- ssh_config(5): <https://man.openbsd.org/ssh_config> (from trained knowledge, not checked in this session)

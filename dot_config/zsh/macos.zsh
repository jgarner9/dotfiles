# macOS-only zsh config, sourced last from ~/.zshrc.
# chezmoi only installs this file on macOS (see .chezmoiignore).

alias ls="ls -G"
alias python="python3"
alias ssh-reload="sudo launchctl stop com.openssh.sshd && sudo launchctl start com.openssh.sshd"
alias saksync="launchctl kickstart -k gui/$(id -u)/dev.jgarner.swiss"

# plugins from Homebrew (zsh-autosuggestions, zsh-syntax-highlighting);
# syntax-highlighting must stay last
if [[ -f /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
	source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
	source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

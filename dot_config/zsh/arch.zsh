# Arch-only zsh config, sourced last from ~/.zshrc.
# chezmoi only installs this file on Arch (see .chezmoiignore).

alias ls="ls --color=auto"
alias spm="sudo pacman"

# Share one agent across terminals; preserve agents forwarded over SSH.
if [[ -z ${SSH_AUTH_SOCK:-} && -n ${XDG_RUNTIME_DIR:-} ]]; then
	export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
fi

# lazy-load nvm: shells start fast, nvm loads on first use of nvm/node/npm/npx
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
	_load_nvm() {
		unset -f nvm node npm npx _load_nvm
		\. "$NVM_DIR/nvm.sh"
		[[ -s "$NVM_DIR/bash_completion" ]] && \. "$NVM_DIR/bash_completion"
	}
	nvm() { _load_nvm && nvm "$@" }
	node() { _load_nvm && node "$@" }
	npm() { _load_nvm && npm "$@" }
	npx() { _load_nvm && npx "$@" }
fi

# plugins from pacman (zsh-autosuggestions, zsh-syntax-highlighting);
# syntax-highlighting must stay last
if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
	source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
	source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

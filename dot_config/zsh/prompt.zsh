# Shared prompt: Starship locally, branch-only fallback on SSH or plain terminals.
zmodload zsh/datetime
autoload -Uz add-zsh-hook
typeset -ga precmd_functions preexec_functions

_bud_prompt_preexec() {
	_bud_prompt_started=$EPOCHREALTIME
}

_bud_prompt_precmd() {
	local cmd_status=$?
	local elapsed=0 branch='' identity='' face='' color='' line='' arrow=''
	if [[ $_bud_prompt_mode == starship ]]; then
		# Starship runs first so both $? and pipestatus reach it untouched.
		cmd_status=${STARSHIP_CMD_STATUS:-0}
		elapsed=$(( ${STARSHIP_DURATION:-0} / 1000.0 ))
	elif [[ -n ${_bud_prompt_started:-} ]]; then
		elapsed=$(( EPOCHREALTIME - _bud_prompt_started ))
	fi
	unset _bud_prompt_started

	# Starship can't color a variable by its value, so each face has its own
	# variable (and its own color in starship.toml). Exactly one is set.
	unset BUD_FACE_OK BUD_FACE_SLOW BUD_FACE_FAIL
	if (( cmd_status != 0 )); then
		face='(╯°□°)╯︵ ┻━┻' color='%F{#ff4b4b}'
		export BUD_FACE_FAIL=$face
	elif (( elapsed >= 2 )); then
		face='(－‿－)' color='%F{#e6ff57}'
		export BUD_FACE_SLOW=$face
	else
		face='(•‿•)' color='%F{#2eff6a}'
		export BUD_FACE_OK=$face
	fi

	if [[ $_bud_prompt_mode == simple ]]; then
		# symbolic-ref reads only the branch, never the working tree.
		branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null)
		# PROMPT_SUBST is off; doubling % also prevents prompt escape injection.
		branch=${branch//\%/%%}
		[[ -n ${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-} ]] && identity='%n@%m '
		if [[ ${TERM:-dumb} == dumb || -v NO_COLOR ]]; then
			# Plain terminals may lack color, icons and box characters.
			PROMPT="${identity}%~${branch:+ git:$branch} ${face} %# "
		else
			# The same frame and colors as starship.toml.
			# The branch icon (U+E0A0) is spelled in bytes: $'\ue0a0' is an error
			# in a non-UTF-8 locale.
			line='%F{#2f5a38}'
			arrow='%F{#2eff6a}'
			(( cmd_status != 0 )) && arrow='%F{#ff4b4b}'
			[[ -n $branch ]] && branch=" ${line}─ %F{#c770ff}"$'\xee\x82\xa0'" $branch"
			PROMPT=$'\n'"${line}╭─ %F{#8ca391}${identity}%B${color}${face}%b ${line}─ %B%F{#00efff}%~%b${branch}"
			PROMPT+=$'\n'"${line}╰─%B${arrow}%(!.#.❯)%b%f "
		fi
	fi
	# Nonzero hook returns stop zsh from running later hooks.
	return 0
}

_bud_prompt_mode=${BUD_PROMPT:-auto}
case $_bud_prompt_mode in
	auto)
		if [[ -n ${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-} ]]; then
			_bud_prompt_mode=simple
		else
			_bud_prompt_mode=starship
		fi ;;
	simple|starship) ;;
	*) _bud_prompt_mode=simple ;;
esac
if [[ ${TERM:-dumb} == dumb || -v NO_COLOR ]] || ! command -v starship >/dev/null 2>&1; then
	_bud_prompt_mode=simple
fi

# Remove our old hooks before rebuilding the order, including mode changes.
add-zsh-hook -d precmd _bud_prompt_precmd
add-zsh-hook -d preexec _bud_prompt_preexec
add-zsh-hook -d precmd prompt_starship_precmd
add-zsh-hook -d preexec prompt_starship_preexec
add-zsh-hook -d precmd vcs_info
# add-zsh-hook unsets an array when its final hook is removed.
(( ${+precmd_functions} )) || precmd_functions=()
(( ${+preexec_functions} )) || preexec_functions=()
unset _bud_prompt_started

if [[ $_bud_prompt_mode == starship ]]; then
	# Reinitializing Starship wraps its own ZLE widget recursively.
	if [[ -z ${_bud_starship_initialized:-} ]]; then
		eval "$(starship init zsh)"
		_bud_starship_prompt=$PROMPT
		_bud_starship_rprompt=$RPROMPT
		_bud_starship_prompt2=$PROMPT2
		_bud_starship_initialized=1
	fi
	setopt PROMPT_SUBST
	PROMPT=$_bud_starship_prompt
	RPROMPT=$_bud_starship_rprompt
	PROMPT2=$_bud_starship_prompt2
	precmd_functions=(prompt_starship_precmd _bud_prompt_precmd ${precmd_functions:#(prompt_starship_precmd|_bud_prompt_precmd)})
	add-zsh-hook preexec prompt_starship_preexec
else
	unsetopt PROMPT_SUBST
	RPROMPT=''
	PROMPT2='> '
	precmd_functions=(_bud_prompt_precmd $precmd_functions)
	_bud_prompt_precmd
fi
add-zsh-hook preexec _bud_prompt_preexec

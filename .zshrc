# Historial básico para que el autocompletado recuerde tus comandos
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt appendhistory

# Activar autocompletado moderno con Tab
autoload -Uz compinit && compinit

# Cargar plugins ligeros de Arch
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Iniciar el prompt Starship
eval "$(starship init zsh)"
# Reemplazos modernos con iconos y colores
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first'
alias tree='eza --tree --icons'
alias cat='bat --paging=never'

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}
alias /fondo="$HOME/.local/bin/elegir-fondo.sh"

(/bin/cat ~/.cache/wal/sequences &)

export XCURSOR_THEME=Bibata-Modern-Classic
export XCURSOR_SIZE=22

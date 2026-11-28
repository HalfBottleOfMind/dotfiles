# ~/.zshrc -> ~/dev/dotfiles/oh-my-zsh/.zshrc
# Общий для macOS и Linux: всё платформенное проверяется на существование.

# Каталог dotfiles, вычисленный через симлинк ~/.zshrc
DOTFILES=${${(%):-%x}:A:h:h}

# ---------------------------------------------------------------------------
# PATH
# ---------------------------------------------------------------------------
# -U: без дублей. Панели tmux наследуют PATH и FPATH (brew экспортирует FPATH)
# и при каждом старте дописывали бы те же пути повторно.
typeset -U path fpath

path=($HOME/.local/bin $path)

# Homebrew: ставим ДО oh-my-zsh, чтобы site-functions попали в fpath до compinit,
# и ПОСЛЕ ~/.local/bin, чтобы brew-бинарники (например go) были первыми, как раньше.
for _brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
	[[ -x $_brew ]] && { eval "$($_brew shellenv)"; break }
done
unset _brew

# (N) — выкинуть путь, если каталога нет на этой машине
path=(
	$HOME/Library/Application\ Support/Herd/bin(N)   # Herd PHP (macOS)
	$HOME/dev/git-fuzzy/bin(N)
	$path
	$HOME/go/bin(N)
	/usr/local/go/bin(N)
	$HOME/.krew/bin(N)
	/opt/nvim-linux64/bin(N)
)

export EDITOR=nvim

# ---------------------------------------------------------------------------
# oh-my-zsh
# ---------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_CUSTOM=${ZSH_CUSTOM:-$ZSH/custom}

# Тема typewritten
ZSH_THEME="typewritten/typewritten"
export TYPEWRITTEN_PROMPT_LAYOUT="singleline"
export TYPEWRITTEN_SYMBOL="$"
export TYPEWRITTEN_RELATIVE_PATH="adaptive"
export TYPEWRITTEN_CURSOR="terminal"

# Цвета zsh-syntax-highlighting (Catppuccin Latte) — до загрузки плагина
source $DOTFILES/oh-my-zsh/theme.zsh

# Напоминать об обновлении, а не останавливать запуск вопросом
zstyle ':omz:update' mode reminder
# Подсказка «для этой команды есть алиас» (чистый zsh, вместо alias-tips на Python)
zstyle ':omz:plugins:alias-finder' autoload yes

# zsh-completions нельзя подключать как обычный плагин: его src должен
# попасть в fpath до compinit (см. README zsh-completions)
fpath+=($ZSH_CUSTOM/plugins/zsh-completions/src(N))

plugins=(
	git
	aliases
	alias-finder
	composer
	docker
	docker-compose
	zsh-interactive-cd
	zsh-autosuggestions
	tmux
	hbom-custom
)
(( $+commands[apt] )) && plugins+=(ubuntu)
plugins+=(zsh-syntax-highlighting)   # должен быть последним

source $ZSH/oh-my-zsh.sh

# ---------------------------------------------------------------------------
# История (дефолты omz: share_history, hist_ignore_space, extended_history и т.д.)
# ---------------------------------------------------------------------------
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS HIST_FIND_NO_DUPS

# ---------------------------------------------------------------------------
# Инструменты
# ---------------------------------------------------------------------------
alias q="exit"
alias c="clear"

# nvm: lazy-load. Node из alias default сразу кладём в PATH,
# а сам nvm.sh (~300ms) подгружаем только при первом вызове `nvm`
export NVM_DIR="$HOME/.nvm"
if [[ -s $NVM_DIR/nvm.sh ]]; then
	_nvm_default=
	[[ -r $NVM_DIR/alias/default ]] && _nvm_default=$(<$NVM_DIR/alias/default)
	_nvm_default=( $NVM_DIR/versions/node/v${_nvm_default#v}(|.*)(N/nOn[1]) )
	if (( $#_nvm_default )); then
		path=($_nvm_default[1]/bin $path)
		nvm() {
			unfunction nvm
			source "$NVM_DIR/nvm.sh" --no-use
			nvm "$@"
		}
	else
		# alias вида lts/* или node — не резолвим сами, грузим nvm как раньше
		source "$NVM_DIR/nvm.sh"
	fi
	unset _nvm_default
fi

(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd j)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

export GPG_TTY=$TTY

# Yandex Cloud CLI
[[ -f $HOME/yandex-cloud/path.bash.inc ]] && source $HOME/yandex-cloud/path.bash.inc
[[ -f $HOME/yandex-cloud/completion.zsh.inc ]] && source $HOME/yandex-cloud/completion.zsh.inc

# SourceCraft CLI
[[ -f $HOME/sourcecraft/path.bash.inc ]] && source $HOME/sourcecraft/path.bash.inc
[[ -f $HOME/sourcecraft/completion.zsh.inc ]] && source $HOME/sourcecraft/completion.zsh.inc

# Herd (macOS)
if [[ -d "$HOME/Library/Application Support/Herd" ]]; then
	export HERD_PHP_84_INI_SCAN_DIR="$HOME/Library/Application Support/Herd/config/php/84/"
	export HERD_PHP_85_INI_SCAN_DIR="$HOME/Library/Application Support/Herd/config/php/85/"
fi

# ---------------------------------------------------------------------------
# fzf
# ---------------------------------------------------------------------------
[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh
export FZF_DEFAULT_OPTS="--border --height 40% --tmux right,50% \
	--color=bg+:#ccd0da,bg:#eff1f5,spinner:#dc8a78,hl:#d20f39 \
	--color=fg:#4c4f69,header:#d20f39,info:#8839ef,pointer:#dc8a78 \
	--color=marker:#7287fd,fg+:#4c4f69,prompt:#8839ef,hl+:#d20f39 \
	--color=selected-bg:#bcc0cc
"
if (( $+commands[fd] )); then
	export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
	export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
	export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
# Превью: Ctrl-T — содержимое файла, Alt-C — дерево каталога (на Arch bat = batcat)
_bat=${commands[bat]:-$commands[batcat]}
[[ -n $_bat ]] && export FZF_CTRL_T_OPTS="--preview '${_bat:t} --color=always --style=numbers --line-range=:300 {}' --preview-window=down,60%"
(( $+commands[eza] )) && export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}' --preview-window=down,60%"
unset _bat

# ---------------------------------------------------------------------------
# sesh (https://github.com/joshmedeski/sesh): Ctrl-B — выбор tmux-сессии
# ---------------------------------------------------------------------------
sesh-sessions() {
	local session
	session=$(sesh list -t -c | fzf --height 40% --reverse --border-label ' sesh ' --border --prompt '⚡  ')
	zle reset-prompt
	[[ -n $session ]] && sesh connect "$session" </dev/tty
}
zle -N sesh-sessions
bindkey '^b' sesh-sessions

# Финальная чистка дублей: присваивание скаляру (`export PATH=...` в чужих скриптах —
# sourcecraft, yc, fzf) обходит typeset -U, а переприсваивание массива его применяет
path=($path)
fpath=($fpath)

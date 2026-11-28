alias hmm='h-m-m'

# Laravel artisan
alias pa='php artisan'
alias pas='php artisan serve'
alias pat='php artisan tinker'

# ls
alias l='ls -lFh'     #size,show type,human readable
alias la='ls -lAFh'   #long list,show almost all,show type,human readable
alias lr='ls -tRFh'   #sorted by date,recursive,show type,human readable
alias lt='ls -ltFh'   #long list,sorted by date,show type,human readable
alias ll='ls -l'      #long list
alias ldot='ls -ld .*'
alias lS='ls -1FSsh'
alias lart='ls -1Fcart'
alias lrt='ls -1Fcrt'
alias lsr='ls -lARFh' #Recursive list of files and directories
alias lsn='ls -1'     #A column contains name of files and directories

# eza: основные алиасы с git-статусом и иконками (остальные выше остаются на ls)
if (( $+commands[eza] )); then
	alias l='eza -lh --git --icons --group-directories-first'
	alias la='eza -lah --git --icons --group-directories-first'
	alias ll='eza -l --git --icons --group-directories-first'
	alias lt='eza -lh --git --icons --sort=modified'
	alias lT='eza --tree --level=2 --icons --git-ignore'
fi

# tmux
alias t='tmux'

# nvim
alias n='nvim'
alias n.='nvim .'

alias lg='lazygit'

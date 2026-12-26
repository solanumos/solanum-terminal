(( ! $+_solanum_reading )) || return 0

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt hist_ignore_all_dups hist_ignore_space share_history interactive_comments auto_cd

typeset -U path
path=("$HOME/.local/bin" "$HOME/bin" "$HOME/.cargo/bin" $path)

autoload -Uz compinit up-line-or-beginning-search down-line-or-beginning-search
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

bindkey -e
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

(( $+commands[mise] )) && eval "$(mise activate zsh)"
if (( $+commands[pyenv] )); then
  export PYENV_ROOT="$HOME/.pyenv"
  eval "$(pyenv init - zsh)"
fi

export LS_COLORS="${LS_COLORS:-di=1;94:ln=1;96:ex=1;92:su=1;91:sg=1;93:tw=1;94:ow=1;94:st=1;94}"
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  alias ll='eza -l --git --group-directories-first'
  alias la='eza -la --git --group-directories-first'
  alias tree='eza --tree'
else
  alias ls='ls --color=auto'
fi
(( $+commands[fdfind] && ! $+commands[fd] )) && alias fd=fdfind
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat=batcat
(( $+commands[bat] || $+commands[batcat] )) && export BAT_THEME=ansi
if (( $+commands[fd] || $+commands[fdfind] )); then
  export FZF_DEFAULT_COMMAND="${commands[fd]:-$commands[fdfind]} --type f --hidden --exclude .git"
fi
[[ $TERM == (xterm-kitty|tmux-256color) ]] && alias ssh='TERM=xterm-256color ssh'
(( $+commands[tmux] )) && alias tmux='tmux -f /usr/share/solanum/terminal/tmux.conf'

if (( $+commands[starship] )); then
  export STARSHIP_CONFIG="$(/usr/lib/solanum/config terminal starship.toml)"
  eval "$(starship init zsh)"
fi

typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES+=(arg0 fg=10,bold precommand fg=10,bold,underline unknown-token fg=1)
_solanum_colours() {
  local colours="$HOME/.local/state/solanum/theme/terminal/colours.zsh"
  [[ -r $colours ]] || colours=/usr/share/solanum/theme/terminal/colours.zsh
  [[ ! -r $colours ]] || source "$colours"
}
_solanum_apart() {
  (( ! $+_solanum_asked && ! $+SOLANUM_HELD )) || print
  typeset -g _solanum_asked=yes
}
_solanum_wiped() {
  [[ $1 != clear ]] || unset _solanum_asked
}
precmd_functions+=(_solanum_colours _solanum_apart)
preexec_functions+=(_solanum_wiped)

alias zsh='env ZDOTDIR=/usr/share/solanum/terminal/zsh zsh'
alias exec='exec '
_solanum_reading=(yes)
{
  if [[ ${ZDOTDIR-} == /usr/share/solanum/terminal/zsh ]]; then
    unset ZDOTDIR
    [[ ${_solanum_yours:-$HOME} == ($HOME|/usr/share/solanum/terminal/zsh) ]] || export ZDOTDIR=$_solanum_yours
    unset _solanum_zsh _solanum_yours
    [[ ! -r ${ZDOTDIR:-$HOME}/.zshrc ]] || source "${ZDOTDIR:-$HOME}/.zshrc"
  fi
  [[ ! -r $HOME/.config/solanum/terminal/zshrc ]] || source "$HOME/.config/solanum/terminal/zshrc"
} always {
  unset _solanum_reading
}

for plugin in /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ ! -r $plugin ]] || source "$plugin"
done
unset plugin

typeset -g _solanum_zsh=$ZDOTDIR
unset ZDOTDIR
[[ ! -r $HOME/.zshenv ]] || source "$HOME/.zshenv"
typeset -g _solanum_yours=${ZDOTDIR:-$HOME}
export ZDOTDIR=$_solanum_zsh

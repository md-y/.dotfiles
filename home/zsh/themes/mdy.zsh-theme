# direnv changes $name while the shell is running, so the single quotes are needed
# to read it each time the prompt is drawn. Nix adds "-env" to the name.
PROMPT='%(?:%{$fg_bold[green]%}:%{$fg_bold[red]%})${${name%-env}:-nix} '
PROMPT+="%{$fg[cyan]%}%c%{$reset_color%}"
PROMPT+=' $(git_prompt_info)'

ZSH_THEME_GIT_PROMPT_PREFIX="%{$reset_color%}%{$fg[yellow]%}("
ZSH_THEME_GIT_PROMPT_SUFFIX=")%{$reset_color%} "
ZSH_THEME_GIT_PROMPT_CLEAN=""
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[red]%}*%{$fg[yellow]%}"

ide() {
  if command -v cursor &>/dev/null; then
    cursor "$@"
  elif command -v code &>/dev/null; then
    code "$@"
  else
    nvim "$@"
  fi
}

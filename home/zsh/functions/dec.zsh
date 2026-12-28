# Set up direnv in the current directory with one of the shells in ~/.dotfiles.
emulate -L zsh

local -a shells=(~/.dotfiles/shells/*.nix(N:t:r))
shells=(${shells:#default})

if (( $# != 1 || ! ${shells[(Ie)$1]} )); then
  print -u2 "usage: dec [shell]"
  print -u2 "shells: $shells"
  return 1
fi

if [[ -e .envrc ]]; then
  print -u2 "dec: .envrc already exists in this directory"
  return 1
fi

{
  # nix-direnv only watches flake.nix and flake.lock by default.
  print "watch_file ~/.dotfiles/shells/$1.nix"
  # The python shells share python.nix and install requirements.txt when they load.
  [[ $1 == python* ]] && print "watch_file ~/.dotfiles/shells/python.nix requirements.txt"
  print "use flake ~/.dotfiles#$1"
} > .envrc

direnv allow

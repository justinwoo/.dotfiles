# Directory jumpers with nested tab completion.
#
# Usage:
#   mkjump NAME DIR
#
# This generates $DOT/local/jump-NAME.rc.bash from $DOT/bash/jump.template
# ($DOT/local is gitignored) and sources it right away. bashrc loads it in
# new shells automatically via $DOT/*/*.rc.bash.
#
# On a new machine, run:
#   mkjump s ~/Code/scarf
#   mkjump lf ~/Code/lf
#
# Then:
#   s                # cd ~/Code/scarf
#   s repo/<TAB>     # completes nested dirs, e.g. s repo/api-server
#   lf cr<TAB>       # completes dirs under ~/Code/lf
#
# To remove one, delete $DOT/local/jump-NAME.rc.bash.
#
# Note: if you install the lf file manager, the lf function will override it.

_jump() {
  local base="$1"; shift
  if [ $# -gt 1 ]; then
    echo "only takes one argument: a folder in $base"
    return 1
  fi
  cd "$base/${1:-}" || echo "error: could not go to $base/${1:-}"
}

_jump_complete() {
  local base="$1" cur="${COMP_WORDS[COMP_CWORD]}" d
  COMPREPLY=()
  [ "$COMP_CWORD" -eq 1 ] || return 0
  local IFS=$'\n'
  for d in $(cd "$base" 2>/dev/null && compgen -d -- "$cur"); do
    COMPREPLY+=("$d/")
  done
  compopt -o nospace 2>/dev/null
}

mkjump() {
  if [ $# -ne 2 ]; then
    echo "usage: mkjump NAME DIR"
    return 1
  fi
  local name="$1" dir out
  dir="$(cd "$2" && pwd)" || return 1
  out="$DOT/local/jump-$name.rc.bash"
  mkdir -p "$DOT/local"
  sed -e "s|__NAME__|$name|g" -e "s|__DIR__|$dir|g" "$DOT/bash/jump.template" > "$out"
  # shellcheck disable=1090
  source "$out"
  echo "wrote $out"
}

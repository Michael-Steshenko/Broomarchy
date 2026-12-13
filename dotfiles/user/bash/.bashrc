# Omarchy environment (OMARCHY_PATH + PATH), needed even for non-interactive shells
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && source /usr/share/omarchy/default/bash/env-bootstrap

# If not running interactively, don't do anything (leave this above the rc source)
[[ $- != *i* ]] && return

# All the default Omarchy aliases and functions
# (don't mess with these directly, just overwrite them here!)
source "$OMARCHY_PATH/default/bash/rc"

# Add your own exports, aliases, and functions here.
#
# Make an alias for invoking commands you use constantly
# alias p='python'

# Remember last working directory across new terminal sessions
_LAST_DIR_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/last-terminal-dir"

_save_last_dir() {
  mkdir -p "${_LAST_DIR_FILE%/*}"
  printf '%s\n' "$PWD" > "$_LAST_DIR_FILE"
}
PROMPT_COMMAND="_save_last_dir${PROMPT_COMMAND:+;$PROMPT_COMMAND}"

# If no explicit directory was passed (starts in $HOME), restore the last directory
if [[ "$PWD" == "$HOME" && -r "$_LAST_DIR_FILE" ]]; then
  _last_dir=$(<"$_LAST_DIR_FILE")
  [[ -d "$_last_dir" ]] && builtin cd -- "$_last_dir"
  unset _last_dir
fi

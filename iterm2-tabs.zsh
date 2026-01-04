# iTerm2 Tab Auto-Naming and Coloring
# Priority: manual name > git repo name > directory name

# Only run in iTerm2
[[ "$TERM_PROGRAM" == "iTerm.app" ]] || return

# Color palette (12 distinct colors)
typeset -a _ITERM2_TAB_COLORS=(
  "230 126 34"   # orange
  "46 204 113"   # green
  "52 152 219"   # blue
  "155 89 182"   # purple
  "241 196 15"   # yellow
  "231 76 60"    # red
  "26 188 156"   # teal
  "243 156 18"   # amber
  "142 68 173"   # violet
  "41 128 185"   # steel blue
  "39 174 96"    # emerald
  "192 57 43"    # crimson
)

# Manual override storage
typeset -g _ITERM2_TAB_MANUAL_NAME=""

# Set tab title via escape codes (both tab and window to override iTerm2 defaults)
_iterm2_set_tab_title() {
  print -Pn "\e]0;$1\a"  # Set both window and tab title
  print -Pn "\e]1;$1\a"  # Set tab title specifically
  print -Pn "\e]2;$1\a"  # Set window title specifically
}

# Hash string to palette index
_iterm2_hash_to_index() {
  local hash=0 str="$1"
  for (( i=0; i<${#str}; i++ )); do
    hash=$(( (hash * 31 + $(printf '%d' "'${str:$i:1}")) % 2147483647 ))
  done
  echo $(( hash % ${#_ITERM2_TAB_COLORS[@]} + 1 ))
}

# Main update function
_iterm2_update_tab() {
  local name

  if [[ -n "$_ITERM2_TAB_MANUAL_NAME" ]]; then
    name="$_ITERM2_TAB_MANUAL_NAME"
  elif git rev-parse --is-inside-work-tree &>/dev/null 2>&1; then
    name="$(basename "$(git rev-parse --show-toplevel 2>/dev/null)")"
  else
    name="${PWD##*/}"
  fi

  _iterm2_set_tab_title "$name"

  local idx=$(_iterm2_hash_to_index "$name")
  local rgb=(${=_ITERM2_TAB_COLORS[$idx]})
  iterm2_tab_color ${rgb[1]} ${rgb[2]} ${rgb[3]}
}

# User commands
tab_name() { _ITERM2_TAB_MANUAL_NAME="$1"; _iterm2_update_tab; }
tab_reset() { _ITERM2_TAB_MANUAL_NAME=""; _iterm2_update_tab; }

# Hooks - use precmd to run after every prompt (overrides iTerm2's default title)
# We add our hook at shell startup completion to ensure it's last in the chain
_iterm2_register_hook() {
  # Remove if already present, then add at end
  precmd_functions=(${precmd_functions:#_iterm2_update_tab})
  precmd_functions+=(_iterm2_update_tab)
  # Also run on directory change for immediate updates
  chpwd_functions+=(_iterm2_update_tab)
  # Run once now
  _iterm2_update_tab
}

# Defer registration until after all other plugins load
if (( ${+precmd_functions} )); then
  _iterm2_register_hook
else
  precmd_functions=(_iterm2_register_hook)
fi

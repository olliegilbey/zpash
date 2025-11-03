#!/usr/bin/env zsh
# zpash - Leader-key framework for zsh
# "Your shell is flat, give it some Zpash"

# Nested keymap structure
typeset -gA ZPASH_KEYMAP
typeset -gA ZPASH_F_MAP    # File operations
typeset -gA ZPASH_P_MAP    # Process operations
typeset -gA ZPASH_Z_MAP    # Zellij operations
typeset -gA ZPASH_ZS_MAP   # Zellij settings

# Root level - uppercase indicates submenu
ZPASH_KEYMAP=(
  f "FILES|_ZPASH_F_MAP"
  p "PROCESS|_ZPASH_P_MAP"
  z "ZELLIJ|_ZPASH_Z_MAP"
)

# File operations
ZPASH_F_MAP=(
  f "find file|zpash_find_file"
  d "find dir|zpash_find_dir"
  r "recent|zpash_recent_files"
)

# Process operations
ZPASH_P_MAP=(
  k "kill|zpash_kill_process"
  l "list|zpash_list_processes"
)

# Zellij operations
ZPASH_Z_MAP=(
  t "new tab|zellij action new-tab"
  p "new pane|zellij action new-pane"
  s "SETTINGS|_ZPASH_ZS_MAP"
)

# Zellij settings (3rd level)
ZPASH_ZS_MAP=(
  l "layout|zellij action change-layout"
  t "theme|zpash_change_theme"
)

# Navigation state
typeset -ga ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Stack for ESC navigation

# Core functions (stubs for now)
zpash_find_file() {
  echo "zpash: find file"
}

zpash_find_dir() {
  echo "zpash: find dir"
}

zpash_recent_files() {
  echo "zpash: recent files"
}

zpash_kill_process() {
  echo "zpash: kill process"
}

zpash_list_processes() {
  echo "zpash: list processes"
}

zpash_change_theme() {
  echo "zpash: change theme"
}

# Check if value is a category (submenu)
zpash_is_category() {
  local value=$1
  [[ $value == *"|_ZPASH_"* ]]
}

# Extract map name from category value
zpash_extract_mapname() {
  local value=$1
  echo ${value##*|}
}

# Show hints for current level
zpash_show_hints() {
  local current_map=$1
  local -n map=$current_map
  local hints=""

  for key in ${(ko)map}; do
    local value=${map[$key]}
    local label=${value%%|*}

    # UPPERCASE = category, lowercase = action
    if [[ $label == [A-Z]* ]]; then
      hints+=" ${key}:${label}"
    else
      hints+=" ${key}:${label}"
    fi
  done

  # Show hints after cursor
  zle -M "zpash>$hints"
}

# Main navigation function
zpash_navigate() {
  local current_map=${ZPASH_MAP_STACK[-1]}
  local keystroke

  zpash_show_hints $current_map
  read -k 1 keystroke

  # Handle ESC - go back one level
  if [[ $keystroke == $'\e' ]]; then
    if (( ${#ZPASH_MAP_STACK} > 1 )); then
      ZPASH_MAP_STACK=("${ZPASH_MAP_STACK[@]:0:-1}")  # Pop stack
      zpash_navigate
    else
      # At root, exit zpash mode
      zle -M ""
      return 0
    fi
    return 0
  fi

  # Lookup keystroke in current map
  local -n map=$current_map
  local value=${map[$keystroke]}

  if [[ -z $value ]]; then
    zle -M "zpash: unknown key '$keystroke'"
    sleep 0.5
    zle -M ""
    return 1
  fi

  # Check if category or action
  if zpash_is_category "$value"; then
    # Push to stack and descend
    local next_map=$(zpash_extract_mapname "$value")
    ZPASH_MAP_STACK+=("$next_map")
    zpash_navigate
  else
    # Execute action
    local handler=${value##*|}
    ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Reset stack
    zle -M ""
    eval "$handler"
  fi
}

# Leader activation - bound to Space in vicmd
zpash_leader_activate() {
  ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Reset stack
  zpash_navigate
  zle reset-prompt
}

# Register ZLE widget and bind to Space in vicmd mode
zle -N zpash_leader_activate
bindkey -M vicmd ' ' zpash_leader_activate

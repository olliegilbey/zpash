#!/usr/bin/env zsh
# zpash - Leader-key framework for zsh
# "Your shell is flat, give it some Zpash"
#
# Usage: ESC → Space → chord
#
# First-class actions (ESC Space then):
#   Tab       → next tab
#   Space     → next pane
#   +/-       → resize increase/decrease
#   h/j/k/l   → focus pane (left/down/up/right)
#
# Submenus:
#   p → pane ops    t → tab ops     f → files
#   x → processes   r → resize dir  m → move pane
#   z → zellij advanced (session/config/quit)
#
# Zellij integration:
#  - Zellij lock mode remapped to Ctrl+\ (avoids Ctrl+g conflict with Claude Code)
#  - Use zpash for most operations, native zellij keybindings still available

# Increase FUNCNEST limit to handle zpash recursion
# Each repeatable command recurses, so allow reasonable depth
FUNCNEST=500

# Nested keymap structure
typeset -gA ZPASH_KEYMAP
typeset -gA ZPASH_F_MAP    # File operations
typeset -gA ZPASH_X_MAP    # Process operations (execute/kill)
typeset -gA ZPASH_Z_MAP    # Zellij advanced operations
typeset -gA ZPASH_ZS_MAP   # Zellij session operations
typeset -gA ZPASH_ZP_MAP   # Zellij pane operations
typeset -gA ZPASH_ZT_MAP   # Zellij tab operations
typeset -gA ZPASH_ZR_MAP   # Zellij resize operations
typeset -gA ZPASH_ZM_MAP   # Zellij move operations

# Root level - first-class immediate actions + submenus
ZPASH_KEYMAP=(
  # Immediate actions (most common)
  $'\t' "next tab|zpash_zellij_next_tab|repeat"
  " " "next pane|zpash_zellij_next_pane|repeat"
  "+" "resize+|zpash_zellij_resize_increase|repeat"
  "-" "resize-|zpash_zellij_resize_decrease|repeat"
  h "focus left|zpash_zellij_focus_left|repeat"
  j "focus down|zpash_zellij_focus_down|repeat"
  k "focus up|zpash_zellij_focus_up|repeat"
  l "focus right|zpash_zellij_focus_right|repeat"

  # Submenus
  p "PANE|_ZPASH_ZP_MAP"
  t "TAB|_ZPASH_ZT_MAP"
  f "FILES|_ZPASH_F_MAP"
  x "PROCESS|_ZPASH_X_MAP"
  r "RESIZE|_ZPASH_ZR_MAP"
  m "MOVE|_ZPASH_ZM_MAP"
  z "ZELLIJ|_ZPASH_Z_MAP"
)

# File operations
ZPASH_F_MAP=(
  f "find file|zpash_find_file"
  d "find dir|zpash_find_dir"
  r "recent|zpash_recent_files"
)

# Process operations (moved from 'p' to 'x')
typeset -gA ZPASH_X_MAP
ZPASH_X_MAP=(
  k "kill|zpash_kill_process"
  l "list|zpash_list_processes"
)

# Zellij advanced operations (session, config, etc)
ZPASH_Z_MAP=(
  s "SESSION|_ZPASH_ZS_MAP"
  c "configure|zpash_zellij_configure"
  a "about|zpash_zellij_about"
  l "lock frames|zellij action toggle-pane-frames"
  q "quit|zellij action quit"
)

# Zellij Pane operations
typeset -gA ZPASH_ZP_MAP
ZPASH_ZP_MAP=(
  n "new|zellij action new-pane"
  x "close|zellij action close-pane"
  c "rename|zellij action rename-pane"
  f "fullscreen|zellij action toggle-fullscreen"
  F "floating|zellij action toggle-floating-panes"
  e "embed|zellij action toggle-pane-embed-or-floating"
  r "split right|zellij action new-pane --direction right"
  d "split down|zellij action new-pane --direction down"
  s "stack|zpash_zellij_stack_panes"
)

# Zellij Tab operations
typeset -gA ZPASH_ZT_MAP
ZPASH_ZT_MAP=(
  n "new|zellij action new-tab"
  h "focus left|zellij action go-to-previous-tab"
  l "focus right|zellij action go-to-next-tab"
  x "close|zellij action close-tab"
  r "rename|zellij action rename-tab"
  s "sync|zellij action toggle-active-sync-tab"
  b "break to tab|zellij action break-pane-to-tab"
  [ "break left|zellij action break-pane-left"
  ] "break right|zellij action break-pane-right"
)

# Zellij Resize operations (repeatable - stay in menu)
typeset -gA ZPASH_ZR_MAP
ZPASH_ZR_MAP=(
  + "increase|zpash_zellij_resize_increase|repeat"
  - "decrease|zpash_zellij_resize_decrease|repeat"
  h "left|zpash_zellij_resize_left|repeat"
  j "down|zpash_zellij_resize_down|repeat"
  k "up|zpash_zellij_resize_up|repeat"
  l "right|zpash_zellij_resize_right|repeat"
)

# Zellij Move operations (repeatable)
typeset -gA ZPASH_ZM_MAP
ZPASH_ZM_MAP=(
  h "left|zpash_zellij_move_left|repeat"
  j "down|zpash_zellij_move_down|repeat"
  k "up|zpash_zellij_move_up|repeat"
  l "right|zpash_zellij_move_right|repeat"
)

# Zellij Session operations
ZPASH_ZS_MAP=(
  d "detach|zellij action detach"
  m "manager|zellij action session-manager"
  s "share|zpash_zellij_share"
  p "plugins|zellij action plugin-manager"
)


# Navigation state
typeset -ga ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Stack for ESC navigation

# Core functions - commands that need input vs immediate execution

# File finding - inserts command template into buffer
zpash_find_file() {
  # Insert find command into buffer, position cursor for input
  if command -v fzf &>/dev/null; then
    LBUFFER="find . -name '"
    RBUFFER="' | fzf"
  else
    LBUFFER="find . -name '"
    RBUFFER="'"
  fi
  zle reset-prompt
  zle vi-insert  # Switch to insert mode for typing
}

zpash_find_dir() {
  if command -v fd &>/dev/null; then
    LBUFFER="fd -t d '"
    RBUFFER="' | fzf"
  else
    LBUFFER="find . -type d -name '"
    RBUFFER="'"
  fi
  zle reset-prompt
  zle vi-insert  # Switch to insert mode for typing
}

zpash_recent_files() {
  LBUFFER="ls -lt | head -20"
  RBUFFER=""
  zle accept-line
}

# Process management - immediate execution
zpash_kill_process() {
  # This will execute immediately
  LBUFFER="ps aux | fzf --header='Select process to kill' | awk '{print \$2}' | xargs kill"
  RBUFFER=""
  zle accept-line
}

zpash_list_processes() {
  LBUFFER="ps aux | less"
  RBUFFER=""
  zle accept-line
}

# Zellij-specific functions
zpash_zellij_stack_panes() {
  LBUFFER="zellij action toggle-pane-frames && zellij action toggle-pane-frames"
  RBUFFER=""
  zle accept-line
}

zpash_zellij_share() {
  echo "zpash: share session (not implemented)" >&2
  # Would need to implement session sharing logic
}

zpash_zellij_configure() {
  # Open config file
  if [[ -f ~/.config/zellij/config.kdl ]]; then
    LBUFFER="${EDITOR:-nvim} ~/.config/zellij/config.kdl"
    RBUFFER=""
    zle accept-line
  else
    echo "zpash: zellij config not found" >&2
  fi
}

zpash_zellij_about() {
  LBUFFER="zellij --version"
  RBUFFER=""
  zle accept-line
}

# First-class zellij navigation functions (most common operations)
# These don't call zle commands to avoid triggering hooks during recursion
zpash_zellij_next_tab() {
  zellij action go-to-next-tab >/dev/null 2>&1
}

zpash_zellij_next_pane() {
  zellij action focus-next-pane >/dev/null 2>&1
}

# Repeatable zellij resize functions
zpash_zellij_resize_increase() {
  zellij action resize increase >/dev/null 2>&1
}

zpash_zellij_resize_decrease() {
  zellij action resize decrease >/dev/null 2>&1
}

zpash_zellij_resize_left() {
  zellij action resize increase left >/dev/null 2>&1
}

zpash_zellij_resize_right() {
  zellij action resize increase right >/dev/null 2>&1
}

zpash_zellij_resize_up() {
  zellij action resize increase up >/dev/null 2>&1
}

zpash_zellij_resize_down() {
  zellij action resize increase down >/dev/null 2>&1
}

# Repeatable zellij move functions
zpash_zellij_move_left() {
  zellij action move-focus left >/dev/null 2>&1
}

zpash_zellij_move_right() {
  zellij action move-focus right >/dev/null 2>&1
}

zpash_zellij_move_up() {
  zellij action move-focus up >/dev/null 2>&1
}

zpash_zellij_move_down() {
  zellij action move-focus down >/dev/null 2>&1
}

# Repeatable zellij focus functions
zpash_zellij_focus_left() {
  zellij action focus-next-pane --direction left >/dev/null 2>&1
}

zpash_zellij_focus_right() {
  zellij action focus-next-pane --direction right >/dev/null 2>&1
}

zpash_zellij_focus_up() {
  zellij action focus-next-pane --direction up >/dev/null 2>&1
}

zpash_zellij_focus_down() {
  zellij action focus-next-pane --direction down >/dev/null 2>&1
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

  # Get the array name without underscore prefix
  local map_name=${current_map#_}

  # Use eval to get keys and values
  eval "local keys=(\${(ko)$map_name})"

  # POSTDISPLAY doesn't support colors, use clean monochrome format
  # At root level, format specially
  if [[ $current_map == "_ZPASH_KEYMAP" ]]; then
    local line1="»"
    local line2="»"
    local actions=""
    local menus=""

    for key in ${keys[@]}; do
      eval "local value=\${${map_name}[\$key]}"
      local label=${value%%|*}

      # Categorize: immediate actions vs submenus
      if [[ $value == *"|repeat" ]] || [[ $key == $'\t' ]] || [[ $key == " " ]]; then
        # Immediate action
        local display_key=$key

        # Group related keys
        if [[ $key == $'\t' ]]; then
          display_key="TAB"
          label="next tab"
        elif [[ $key == " " ]]; then
          display_key="SPACE"
          label="next pane"
        elif [[ $key == "+" ]]; then
          continue  # Skip, handle with -
        elif [[ $key == "-" ]]; then
          display_key="+-"
          label="resize"
        elif [[ $key == "h" ]]; then
          continue  # Skip, handle with l
        elif [[ $key == "j" ]]; then
          continue  # Skip, handle with l
        elif [[ $key == "k" ]]; then
          continue  # Skip, handle with l
        elif [[ $key == "l" ]]; then
          display_key="hjkl"
          label="focus"
        fi

        actions+=" | ${display_key}:${label}"
      else
        # Submenu
        local display_key=$key
        menus+=" | ${display_key}:${label}"
      fi
    done

    line1+="${actions} |"
    line2+="${menus} |"

    POSTDISPLAY=$'\n'"${line1}"$'\n'"${line2}"
  else
    # For submenus, show simpler format
    local hints="»"
    for key in ${keys[@]}; do
      eval "local value=\${${map_name}[\$key]}"
      local label=${value%%|*}

      hints+=" | ${key}:${label}"
    done
    hints+=" |"

    POSTDISPLAY=$'\n'"${hints}"
  fi
}

# Main navigation function
zpash_navigate() {
  local current_map=${ZPASH_MAP_STACK[-1]}
  local keystroke

  # Set hints in POSTDISPLAY
  zpash_show_hints $current_map

  # Temporarily disable starship hook to prevent recursion, then trigger display refresh
  local hook_disabled=0
  if (( ${+functions[zle-keymap-select]} )); then
    functions[_zpash_saved_hook]=$functions[zle-keymap-select]
    function zle-keymap-select() { : }  # Replace with no-op
    hook_disabled=1
  fi

  zle -R  # Trigger display refresh to show POSTDISPLAY

  # Restore starship hook
  if (( hook_disabled )); then
    functions[zle-keymap-select]=$functions[_zpash_saved_hook]
    unset 'functions[_zpash_saved_hook]'
  fi

  # Read single keystroke
  read -k 1 keystroke 2>/dev/null

  # Clear hints display
  POSTDISPLAY=""

  # Handle 'i' - immediate exit to insert mode from any depth
  if [[ $keystroke == "i" ]]; then
    ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Reset stack
    POSTDISPLAY=""
    zle vi-insert  # Enter insert mode
    return 0
  fi

  # Handle ESC - go back one level
  if [[ $keystroke == $'\e' ]]; then
    if (( ${#ZPASH_MAP_STACK} > 1 )); then
      ZPASH_MAP_STACK=("${ZPASH_MAP_STACK[@]:0:-1}")  # Pop stack
      zpash_navigate  # Recurse to show parent menu
      return
    else
      # At root, exit zpash mode
      return 0
    fi
  fi

  # Lookup keystroke in current map
  local map_name=${current_map#_}
  eval "local value=\${${map_name}[\$keystroke]}"

  if [[ -z $value ]]; then
    POSTDISPLAY=$'\n'"zpash: unknown key '$keystroke'"
    sleep 0.5
    POSTDISPLAY=""
    zpash_navigate  # Recurse to retry
    return
  fi

  # Check if category or action
  if zpash_is_category "$value"; then
    # Push to stack and descend
    local next_map=$(zpash_extract_mapname "$value")
    ZPASH_MAP_STACK+=("$next_map")
    zpash_navigate  # Recurse to show submenu
    return
  else
    # Parse the value: "label|handler|repeat"
    local handler=${value#*|}  # Remove label
    local is_repeat=""

    # Check if it has a repeat flag
    if [[ $handler == *"|repeat" ]]; then
      is_repeat="yes"
      handler=${handler%|repeat}  # Remove repeat flag
    fi

    # Execute action
    if [[ $is_repeat != "yes" ]]; then
      ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Reset stack only if not repeatable
      POSTDISPLAY=""
    fi

    # Check if it's a direct command or a function
    if [[ $handler == zpash_* ]]; then
      # It's a zpash function, call it (they don't call zle commands)
      $handler

      # If repeatable, recurse to show hints again
      if [[ $is_repeat == "yes" ]]; then
        zpash_navigate  # Recurse for next command
        return
      else
        return 0  # Exit after non-repeatable action
      fi
    else
      # It's a direct command, execute it
      POSTDISPLAY=""
      ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Always reset for direct commands
      LBUFFER="$handler"
      RBUFFER=""
      zle accept-line
      return 0
    fi
  fi
}

# Leader activation - bound to Space in vicmd
zpash_leader_activate() {
  # Clear any residual display state
  POSTDISPLAY=""

  ZPASH_MAP_STACK=("_ZPASH_KEYMAP")  # Reset stack
  zpash_navigate

  # Final cleanup
  POSTDISPLAY=""
}

# Register ZLE widgets for all zpash functions
zle -N zpash_leader_activate
zle -N zpash_find_file
zle -N zpash_find_dir
zle -N zpash_recent_files
zle -N zpash_kill_process
zle -N zpash_list_processes
zle -N zpash_zellij_stack_panes
zle -N zpash_zellij_share
zle -N zpash_zellij_configure
zle -N zpash_zellij_about
# First-class zellij functions
zle -N zpash_zellij_next_tab
zle -N zpash_zellij_next_pane
# Repeatable zellij functions
zle -N zpash_zellij_resize_increase
zle -N zpash_zellij_resize_decrease
zle -N zpash_zellij_resize_left
zle -N zpash_zellij_resize_right
zle -N zpash_zellij_resize_up
zle -N zpash_zellij_resize_down
zle -N zpash_zellij_move_left
zle -N zpash_zellij_move_right
zle -N zpash_zellij_move_up
zle -N zpash_zellij_move_down
zle -N zpash_zellij_focus_left
zle -N zpash_zellij_focus_right
zle -N zpash_zellij_focus_up
zle -N zpash_zellij_focus_down

# Bind Space in vicmd mode
bindkey -M vicmd ' ' zpash_leader_activate

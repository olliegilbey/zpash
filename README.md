# zpash

> "Your shell is flat, give it some Zpash"

Leader-key framework for zsh that brings Spacemacs/Doom muscle memory to your shell.

## What is zpash?

zpash is a pure ZLE (Zsh Line Editor) framework that adds vim-style leader-key bindings to your shell. Press `ESC` to enter vi command mode, then `Space` to activate the leader, then chord to execute commands.

**Example:** `ESC Space f f` opens file finder, `ESC Space p n` creates new pane in Zellij.

It feels instant (<50ms response), shows which-key style hints, and works in pure zsh without dependencies.

## Quick Start

```zsh
# Load zpash
source zpash.zsh

# Use it (in zsh vi-mode)
ESC → Space → chord
```

### Navigation

- **ESC** - go back one level in menu hierarchy
- **i** - exit zpash and enter insert mode from anywhere
- **Repeatable commands** - keep pressing keys without re-entering leader (e.g., `ESC Space + + + +` resizes multiple times)

### Command Categories

zpash organizes commands into logical groups:

- **First-class actions** - most common operations at root level (Tab/Space/hjkl/+/-)
- **Files & directories** - find, navigate, recent files
- **Processes** - list, kill, manage
- **Shell integration** - Zellij pane/tab/resize/move/session management
- **More submenus** - extensible hierarchy for your workflow

## Features

- **Pure ZLE** - single file, zero dependencies
- **Fast** - <50ms response, feels instant
- **Which-key hints** - shows available commands inline
- **Hierarchical** - nested menus with ESC back-navigation
- **Repeatable** - hold keys for continuous actions
- **Vi-mode native** - works seamlessly with zsh vi-mode

## Requirements

- zsh with vi-mode enabled (`bindkey -v`)
- Optional: fzf, fd for enhanced file finding
- Optional: Zellij for terminal multiplexing commands

## Installation

```zsh
# Add to ~/.zshrc
source /path/to/zpash.zsh
```

## Design Philosophy

zpash validates the leader-key UX for shells. It prioritizes:

- **Feel** over features - subjectively "right" > feature count
- **Speed** over complexity - instant response, minimal code
- **Ergonomics** over shortcuts - spacebar-based, no ctrl combos
- **Iteration** over architecture - test in real shell, refine UX

## Known Issues

- Minor: Starship prompt color bleed in which-key hints (visual only, doesn't affect functionality)

## License

MIT

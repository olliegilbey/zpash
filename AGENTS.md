"Your shell is flat, give it some Zpash"

zpash is a zsh-only leader-key framework built directly in ZLE normal mode, vi-mode, vicmd.
Press `ESC` (entrypoint for zsh vi-mode) → `<Space>` → chord (e.g., `<Space>pn` creates a "pane", "new" in zellij). Transfers vim/Spacemacs muscle memory to shell workflows.

zpash is a pure ZLE MVP validating leader-key UX for shells. Single file, zero deps, <50ms response. Focus:
files/dirs/processes/shell (skip git/ripgrep). Human tests in real shell to validate feel. Speed and subjective
rightness > feature count.

goal: build the mimimal zpash test flow/ergonomics before deeper architecture.
trigger: <Esc> enters the zsh-native vi-mode: at this point, the ability to use zpash is enabled and: <Space> → enters zpash leader.
https://github.com/zsh-users/zsh/blob/master/Src/Zle/zle_bindings.c#L325 contains the current zsh vicmdbind for the <Space> key - this is what zpash works off of.

mappings minimal: zellij panes/tabs, todotxt add/view aliases, cd/zoxide finder, process list/kill, ripgrep search, light git (status/add/commit/push).
focus: feel fast, no ctrl combos, spacebar ergonomics.
inspiration: spacemacs/doom leader-key, which-key hints, lazyvim defaults, starship/zoxide polish.
tone: serious but minimal project; needs working standalone daily use.
directive: preserve this context, help refine zle implementation, keymap logic, and prompt hints for zpash without overextending scope. keep answers short, technical, actionable. test usability over architecture.

  ## Architecture

  - **Pure ZLE:** Single file `zpash.zsh`, 500-800 lines max
  - **Zero deps:** fzf optional enhancement, graceful fallback
  - **Performance:** <50ms response time, feels instant
  - **Scope:** Files, directories, processes, shell integration
  - **Out of scope:** Git, ripgrep (complex argument handling deferred)

  ## Success Criteria

  - Subjectively feels "right" and instant
  - 10+ useful chords implemented
  - No conflicts with existing vim bindings
  - Works in pure zsh without external tools

Agent implements → human tests in live shell → iterate on feel. Speed and UX trump features.

TODOS are stored in Linear, in the zpash project, as issues. In Claude Code, use the linear agent to understand project.

Be concise, sacrifice grammar to for the sake of concision in messages and commits.

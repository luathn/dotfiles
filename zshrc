# Options
setopt PROMPT_SUBST              # Expand parameters in the prompt.

# History
HISTSIZE=10000                   # Set history size.
SAVEHIST=10000                   # Save history after logout.

setopt EXTENDED_HISTORY          # Write the history file in the ':start:elapsed;command' format.
setopt SHARE_HISTORY             # Share history between all sessions (also appends immediately).
setopt HIST_IGNORE_ALL_DUPS      # Delete an old recorded event if a new event is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not display a previously found event.
setopt HIST_IGNORE_SPACE         # Do not record an event starting with a space.
setopt HIST_SAVE_NO_DUPS         # Do not write a duplicate event to the history file.
setopt HIST_VERIFY               # Do not execute immediately upon history expansion.
setopt HIST_NO_STORE             # Do not record the `history` command.

# Environment
export LANG=en_US.UTF-8
export EDITOR="nvim"

typeset -U path PATH             # Remove duplicate entries from PATH.
path=(
  "${ASDF_DATA_DIR:-$HOME/.asdf}/shims"
  /opt/homebrew/bin
  "$HOME/.local/bin"
  $path
)
export PATH

# Aliases
alias ls="ls --color=auto"

# Widgets
function ai_helper() {
  BUFFER=$(~/dotfiles/llm.sh "$BUFFER. Output only the raw bash command as plain text, with no Markdown, code fences, backticks or explanation.")
  CURSOR=${#BUFFER}
}
zle -N ai_helper

# Key bindings
stty -ixon                       # Free ^s and ^q from terminal flow control.
bindkey -v                       # Vi mode.
bindkey "^a" beginning-of-line
bindkey "^e" end-of-line
bindkey "^b" backward-char
bindkey "^f" forward-char
bindkey "^u" kill-whole-line
bindkey "^w" backward-kill-word
bindkey "^n" history-search-forward
bindkey "^p" history-search-backward
bindkey "^s" history-incremental-search-backward
bindkey "^?" backward-delete-char
bindkey "^ " autosuggest-accept  # Widget comes from zsh-autosuggestions.
bindkey "^h" ai_helper

# Prompt
autoload -Uz vcs_info add-zsh-hook
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats '%b '
PROMPT='%F{blue}%~%f %F{red}${vcs_info_msg_0_}%f
$ '

# Plugins
source ~/.zsh/zsh-defer/zsh-defer.plugin.zsh
zsh-defer source ~/.zsh/zsh-fzf.zsh
zsh-defer source ~/.zsh/zsh-export-path.zsh
zsh-defer source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
zsh-defer source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Local
[[ -f ~/.zsh_local ]] && source ~/.zsh_local

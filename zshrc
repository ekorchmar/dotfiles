# Autocompletion colors
# Catppuccin Mocha Theme (for zsh-syntax-highlighting)
#
# Paste this files contents inside your ~/.zshrc before you activate zsh-syntax-highlighting
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main cursor)
typeset -gA ZSH_HIGHLIGHT_STYLES

# Main highlighter styling: https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/docs/highlighters/main.md
#
## General
### Diffs
### Markup
## Classes
## Comments
ZSH_HIGHLIGHT_STYLES[comment]='fg=#585b70'
## Constants
## Entitites
## Functions/methods
ZSH_HIGHLIGHT_STYLES[alias]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[function]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[command]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#a6e3a1,italic'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#fab387,italic'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#fab387'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#fab387'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#cba6f7'
## Keywords
## Built ins
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#a6e3a1'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=#a6e3a1'
## Punctuation
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#f38ba8'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-unquoted]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg=#f38ba8'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=#f38ba8'
ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]='fg=#f38ba8'
## Serializable / Configuration Languages
## Storage
## Strings
ZSH_HIGHLIGHT_STYLES[command-substitution-quoted]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter-quoted]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument-unclosed]='fg=#eba0ac'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#f9e2af'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument-unclosed]='fg=#eba0ac'
ZSH_HIGHLIGHT_STYLES[rc-quote]='fg=#f9e2af'
## Variables
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument-unclosed]='fg=#eba0ac'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[named-fd]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[numeric-fd]='fg=#cdd6f4'
## No category relevant in spec
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#eba0ac'
ZSH_HIGHLIGHT_STYLES[path]='fg=#cdd6f4,underline'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]='fg=#f38ba8,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#cdd6f4,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]='fg=#f38ba8,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#cba6f7'
#ZSH_HIGHLIGHT_STYLES[command-substitution]='fg=?'
#ZSH_HIGHLIGHT_STYLES[command-substitution-unquoted]='fg=?'
#ZSH_HIGHLIGHT_STYLES[process-substitution]='fg=?'
#ZSH_HIGHLIGHT_STYLES[arithmetic-expansion]='fg=?'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-unclosed]='fg=#eba0ac'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[default]='fg=#cdd6f4'
ZSH_HIGHLIGHT_STYLES[cursor]='fg=#cdd6f4'

export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4
--multi
--prompt=\"󰣐 : \"
--height=60%
--border
--layout=reverse
"
# --preview=\"bat --color=always --style=plain --line-range :500 {}\"

# Prevent R from creating a library in the home directory
export R_LIBS_USER=${XDG_DATA_HOME:-$HOME/.local/share}/R/%p-library/%v

# FIXME: Find out what exactly is broken. For now, just do this:
export FZF_TMUX_HEIGHT=60%

#fzf integration
eval "$(fzf --zsh)"

# The following lines were added by compinstall
zstyle ':completion:*' completer _expand _complete _ignored _correct _approximate
zstyle ':completion:*' matcher-list '' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'l:|=* r:|=*' 'r:|[._-]=** r:|=**'
zstyle :compinstall filename '/home/ekorchmar/.zshrc'
zstyle ':completion:*:*:-command-:*:*' ignored-patterns '^_'

# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enable group support
# NOTE: don't use escape sequences (like '%F{red}%d%f') here, fzf-tab will ignore them
zstyle ':completion:*:descriptions' format '[%d]'
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# switch group using `<` and `>`
zstyle ':fzf-tab:*' switch-group '<' '>'

autoload -Uz compinit
compinit

HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
setopt autocd beep extendedglob
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups
unsetopt nomatch

# Starsip prompt
source <(starship init zsh --print-full-init)
# If we are in TTY, use legacy color config
if [[ $XDG_SESSION_TYPE == "tty" ]] && [[ -z $SSH_CONNECTION ]]; then
    export STARSHIP_CONFIG=~/.config/starship_tty.toml
fi

bindkey -e

# Replace builtins with better alternatives
alias grep='grep --color=auto'
alias ip='ip -color=auto'
alias diff='diff --color=auto'
alias cat='bat'
alias ls='eza'
alias l='eza -la --icons --git --group-directories-first -h'

# Mnemonics
alias c='clear'
alias lzg=lazygit
alias lzd=lazydocker
alias cg='cd $(git root)'

# Vim workflow
alias :q='exit'
alias :wq='exit'
alias :wqa='exit'
alias :qa='exit'
alias :w='echo "👌"'

# If not on Android:
if [[ -z $ANDROID_DATA ]]; then
    alias yoink='paru -Syu'
    alias yeet='paru -Rnscu'

    # Neovim everywhere
    alias nano=nvim
    alias vi=nvim
    alias vim=nvim

    # Some env variables for common programs
    export EDITOR=nvim
    # In WezTerm, edit in a pane split to the right and wait until it closes
    [[ -n $WEZTERM_PANE ]] && EDITOR='sh -c '\''p=$(wezterm cli split-pane --right --cwd "$PWD" -- nvim "$@") || exec nvim "$@"; while wezterm cli list --format json | jq -e --argjson p "$p" "any(.[]; .pane_id == \$p)" >/dev/null; do sleep 0.2; done'\'' sh'
    export VISUAL=$EDITOR
    export BROWSER=qutebrowser
    export TERMINAL=wezterm
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT="-c"

    # Docker with X11 support
    if [[ -v DISPLAY ]]; then
        alias listen_x11="xhost +local:"
        function docker_run_x11() {
            xhost +local:
            docker run -e "DISPLAY=$DISPLAY" \
                --mount type=bind,src=/tmp/.X11-unix,dst=/tmp/.X11-unix \
                --device=/dev/dri:/dev/dri \
                --restart=no \
                -dt \
                "$@"
            }
    fi
else
    export TERMUX_X11_XSTARTUP="xfce4-session"
fi

# Update all the things
alias dopamine='topgrade'

# Serve current directory as a static website
alias pyhttp='python -m http.server --directory . & xdg-open http://localhost:8000'

# DIRSTACKSIZE='20'

setopt AUTO_PUSHD PUSHD_SILENT PUSHD_TO_HOME CD_SILENT

## Remove duplicate entries
setopt PUSHD_IGNORE_DUPS

## This reverts the +/- operators.
setopt PUSHD_MINUS

## Explicit link resolution on cd
setopt CHASE_LINKS


if [[ "$(uname)" == "Darwin" ]]; then
    source /opt/local/share/nvm/init-nvm.sh
    source /opt/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    source /opt/local/share/fzf/shell/key-bindings.zsh
    # Add cargo bin as path
    export PATH="$HOME/.cargo/bin:$PATH"
elif [[ -z $ANDROID_DATA ]]; then
    source /usr/share/zsh/plugins/fzf-tab-source/fzf-tab.plugin.zsh
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

    # preview directory's content with eza when completing cd
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath --icons --git --group-directories-first '
fi

source <(zoxide init zsh --cmd cd)
source <(direnv hook zsh)

# Fix delete
bindkey "^[[3~" delete-char

# yazi
function yy() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}


# ripgrep interactive with fzf
function rr() {
 local query=""
 local rg_args=()

 if [[ $# -gt 0 ]]; then
     query="${@: -1}"
     if [[ $# -gt 1 ]]; then
         rg_args=("${@:1:$# - 1}")
     fi
 fi

(RELOAD="reload:rg --column --color=always --smart-case ${rg_args[@]} {q} || :"
 fzf --disabled \
     --query "$1" \
     --border-label "Searching file contents" \
     --ansi \
     --bind "start:$RELOAD" --bind "change:$RELOAD" \
     --delimiter : \
     --preview "bat --style=plain,numbers,changes --color=always --highlight-line {2} {1}" \
     --preview-window '~4,+{2}+4/3' \
     --bind 'enter:become:nvim {1} +{2}'
     )
}

# fzf as file finder
function nf() {
 local query=""
 local fzf_args=()
 
 if [[ $# -gt 0 ]]; then
     query="${@: -1}"
     if [[ $# -gt 1 ]]; then
         fzf_args=("${@:1:$# - 1}")
     fi
 fi
 
 fzf "${fzf_args[@]}" \
     --query "$query" \
     --ansi \
     --border-label "Searching file names" \
     --delimiter : \
     --preview="bat --color=always --style=plain,numbers --line-range :500 {}" \
     --bind 'enter:become:nvim {1}'
}

# Transient Starship prompt
zle-line-init() {
  emulate -L zsh

  [[ $CONTEXT == start ]] || return 0

  while true; do
    zle .recursive-edit
    local -i ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break
    [[ -o ignore_eof ]] || exit 0
  done

  local saved_prompt=$PROMPT
  local saved_rprompt=$RPROMPT

  # Set prompt value from character module
  PROMPT="$(starship module time)\
  $(starship module -s ${STARSHIP_CMD_STATUS:-0} character)"
  RPROMPT=''
  zle .reset-prompt
  PROMPT=$saved_prompt
  RPROMPT=$saved_rprompt

  if (( ret )); then
    zle .send-break
  else
    zle .accept-line
  fi
  return ret
}

zle -N zle-line-init

# Ctrl+X Ctrl+E to edit command line in editor
autoload -z edit-command-line
zle -N edit-command-line
bindkey "^X^E" edit-command-line

# Music's the odyssey
# It's here for you, for me
# Just listen, find the magic key
bindkey " " magic-space

# If in SSH session, report what we got
if [[ -n $SSH_CONNECTION ]]; then
    fastfetch
fi

# Runic ZSH Theme
# Converted from fish theme

# ===========================
# Segment separators (Powerline)
# ===========================
SEGMENT_SEPARATOR=$'\uE0B0'
RIGHT_SEGMENT_SEPARATOR=$'\uE0B2'

# ===========================
# Color definitions (hex colors)
# ===========================
RUNIC_WHITE='#B4C6D2'
RUNIC_TURQUOISE='#598C92'
RUNIC_ORANGE='#FE7040'
RUNIC_YELLOW='#FFB15B'
RUNIC_GOLD='#FE9154'
RUNIC_GREEN='#48993A'
RUNIC_HOTPINK='#DF005F'
RUNIC_BLUE='#6087AE'
RUNIC_LIMEGREEN='#C0BB49'
RUNIC_PURPLE='#8D507A'
RUNIC_RED='#e70e0e'
RUNIC_BLACK='#2c2d39'

# ===========================
# Color settings (customizable)
# ===========================
: ${COLOR_VIRTUAL_ENV_BG:=$RUNIC_WHITE}
: ${COLOR_VIRTUAL_ENV_STR:=$RUNIC_BLACK}
: ${COLOR_USER_BG:=$RUNIC_BLACK}
: ${COLOR_USER_STR:=$RUNIC_YELLOW}
: ${COLOR_DIR_BG:=$RUNIC_BLUE}
: ${COLOR_DIR_STR:=$RUNIC_BLACK}
: ${COLOR_HG_CHANGED_BG:=$RUNIC_YELLOW}
: ${COLOR_HG_CHANGED_STR:=$RUNIC_BLACK}
: ${COLOR_HG_BG:=green}
: ${COLOR_HG_STR:=$RUNIC_BLACK}
: ${COLOR_GIT_DIRTY_BG:=$RUNIC_GOLD}
: ${COLOR_GIT_DIRTY_STR:=$RUNIC_BLACK}
: ${COLOR_GIT_BG:=green}
: ${COLOR_GIT_STR:=$RUNIC_BLACK}
: ${COLOR_SVN_BG:=green}
: ${COLOR_SVN_STR:=$RUNIC_BLACK}
: ${COLOR_STATUS_NONZERO_BG:=$RUNIC_BLACK}
: ${COLOR_STATUS_NONZERO_STR:=$RUNIC_RED}
: ${COLOR_STATUS_SUPERUSER_BG:=$RUNIC_BLACK}
: ${COLOR_STATUS_SUPERUSER_STR:=$RUNIC_YELLOW}
: ${COLOR_STATUS_JOBS_BG:=$RUNIC_BLACK}
: ${COLOR_STATUS_JOBS_STR:=$RUNIC_TURQUOISE}
: ${COLOR_STATUS_PRIVATE_BG:=$RUNIC_BLACK}
: ${COLOR_STATUS_PRIVATE_STR:=$RUNIC_PURPLE}

# Vi mode colors
: ${COLOR_VI_MODE_NORMAL:=green}
: ${COLOR_VI_MODE_INSERT:=$RUNIC_BLUE}
: ${COLOR_VI_MODE_VISUAL:=$RUNIC_RED}

# ===========================
# Git settings
# ===========================
: ${GIT_PROMPT_UNTRACKED_FILES:=normal}
GIT_PROMPT_CHAR_DIRTY='±'
GIT_PROMPT_CHAR_CLEAN=''

# ===========================
# State variables
# ===========================
CURRENT_BG='NONE'

# ===========================
# Helper functions
# ===========================

# Parse git dirty state
parse_git_dirty() {
    local git_status
    git_status=$(command git status --porcelain --ignore-submodules=dirty 2>/dev/null)
    if [[ -n "$git_status" ]]; then
        echo -n "$GIT_PROMPT_CHAR_DIRTY"
    else
        echo -n "$GIT_PROMPT_CHAR_CLEAN"
    fi
}

# Draw a left prompt segment
# Args: $1=bg_color, $2=fg_color, $3=content
prompt_segment() {
    local bg fg content
    [[ -n "$1" ]] && bg="$1" || bg="default"
    [[ -n "$2" ]] && fg="$2" || fg="default"
    content="$3"

    if [[ -n "$content" ]]; then
        # Draw connector line
        if [[ $UID -eq 0 ]]; then
            echo -n "%F{$RUNIC_RED}─%f"
        else
            echo -n "%F{$RUNIC_PURPLE}─%f"
        fi

        # Draw right separator into new segment
        echo -n "%K{default}%F{$bg}${RIGHT_SEGMENT_SEPARATOR}%f"

        # Draw content
        echo -n "%K{$bg}%F{$fg}${content}%f"

        # Draw left separator out of segment
        echo -n "%k%F{$bg}${SEGMENT_SEPARATOR}%f"

        CURRENT_BG="$bg"
    fi
}

# Draw a right prompt segment
prompt_right_segment() {
    local bg fg content
    [[ -n "$1" ]] && bg="$1" || bg="default"
    [[ -n "$2" ]] && fg="$2" || fg="default"
    content="$3"

    if [[ -n "$content" ]]; then
        # Draw right separator
        echo -n "%K{default}%F{$bg}${RIGHT_SEGMENT_SEPARATOR}%f"

        # Draw content
        echo -n "%K{$bg}%F{$fg}${content}%f"

        # Draw left separator and connector
        echo -n "%k%F{$bg}${SEGMENT_SEPARATOR}%f"

        if [[ $UID -eq 0 ]]; then
            echo -n "%F{$RUNIC_RED}─%f"
        else
            echo -n "%F{$RUNIC_PURPLE}─%f"
        fi
    fi
}

# ===========================
# Theme components
# ===========================

# Virtual environment prompt
prompt_virtual_env() {
    local envs=()

    if [[ -n "$VIRTUAL_ENV" ]]; then
        envs+=("py[$(basename $VIRTUAL_ENV)]")
    fi

    if [[ -n "$IN_NIX_SHELL" ]]; then
        envs+=("nix[$IN_NIX_SHELL]")
    fi

    if [[ ${#envs[@]} -gt 0 ]]; then
        prompt_segment "$COLOR_VIRTUAL_ENV_BG" "$COLOR_VIRTUAL_ENV_STR" "${(j: :)envs}"
    fi
}

# Git prompt
prompt_git() {
    if command git rev-parse --is-inside-work-tree &>/dev/null; then
        local dirty ref branch branch_symbol
        dirty=$(parse_git_dirty)
        ref=$(command git symbolic-ref HEAD 2>/dev/null)

        if [[ $? -gt 0 ]]; then
            local short_ref=$(command git show-ref --head -s --abbrev | head -n1 2>/dev/null)
            ref="➦ $short_ref"
        fi

        branch_symbol=$'\uE0A0'
        branch="${ref/refs\/heads\//$branch_symbol }"

        if [[ -n "$dirty" ]]; then
            prompt_segment "$COLOR_GIT_DIRTY_BG" "$COLOR_GIT_DIRTY_STR" "$branch $dirty"
        else
            prompt_segment "$COLOR_GIT_BG" "$COLOR_GIT_STR" "$branch"
        fi
    fi
}

# Mercurial prompt
prompt_hg() {
    if command hg id &>/dev/null; then
        local branch bookmark state revision branch_symbol prompt_text
        branch=$(command hg id -b 2>/dev/null)
        bookmark=$(hg bookmarks 2>/dev/null | sed -nr 's/^.*\*\ +\b(\w*)\ +.*$/:\1/p')
        revision=$(command hg id -n 2>/dev/null)
        branch_symbol=$'\uE0A0'
        prompt_text="$branch_symbol $branch$bookmark:$revision"

        # Check if dirty
        if hg status 2>/dev/null | grep -q -e "^[AMRI!?]"; then
            prompt_segment "$COLOR_HG_CHANGED_BG" "$COLOR_HG_CHANGED_STR" "$prompt_text ±"
        else
            prompt_segment "$COLOR_HG_BG" "$COLOR_HG_STR" "$prompt_text"
        fi
    fi
}

# SVN prompt
prompt_svn() {
    if command svn info &>/dev/null; then
        local branch revision branch_symbol
        branch=$(svn info 2>/dev/null | awk -F/ '/^URL:/ { for (i=0; i<=NF; i++) { if ($i == "branches" || $i == "tags") { print $(i+1); break; }; if ($i == "trunk") { print $i; break; } } }')
        revision=$(svn info 2>/dev/null | sed -n 's/Revision:\ //p')
        branch_symbol=$'\uE0A0'
        prompt_segment "$COLOR_SVN_BG" "$COLOR_SVN_STR" "$branch_symbol $branch:$revision"
    fi
}

# SSH indicator
prompt_ssh() {
    if [[ -n "$SSH_TTY" ]]; then
        prompt_segment "$RUNIC_WHITE" "$RUNIC_BLUE" "ssh"
    fi
}

# Status indicators (jobs, superuser, etc.) for left prompt
prompt_status_left() {
    # Jobs indicator
    if [[ $(jobs -l | wc -l) -gt 0 ]]; then
        prompt_segment "$COLOR_STATUS_JOBS_BG" "$COLOR_STATUS_JOBS_STR" "⚙"
    fi

    # Superuser indicator
    if [[ $UID -eq 0 ]]; then
        prompt_segment "$COLOR_STATUS_SUPERUSER_BG" "$COLOR_STATUS_SUPERUSER_STR" "⚡"
    fi
}

# Status indicators for right prompt
prompt_status_right() {
    # Jobs indicator
    if [[ $(jobs -l | wc -l) -gt 0 ]]; then
        prompt_right_segment "$COLOR_STATUS_JOBS_BG" "$COLOR_STATUS_JOBS_STR" "⚙"
    fi
}

# Print duration in human readable format
print_duration() {
    local duration=$1
    local millis=$((duration % 1000))
    local seconds=$((duration / 1000 % 60))
    local minutes=$((duration / 60000 % 60))
    local hours=$((duration / 3600000 % 60))

    if [[ $duration -lt 60000 ]]; then
        printf "%d.%03ds" $seconds $millis
    elif [[ $duration -lt 3600000 ]]; then
        printf "%02d:%02d.%03d" $minutes $seconds $millis
    else
        printf "%02d:%02d:%02d.%03d" $hours $minutes $seconds $millis
    fi
}

# Vi mode indicator
prompt_vi_mode() {
    case ${KEYMAP:-main} in
        vicmd)
            prompt_right_segment "$COLOR_VI_MODE_NORMAL" "$RUNIC_BLACK" "N"
            ;;
        main|viins)
            prompt_right_segment "$COLOR_VI_MODE_INSERT" "$RUNIC_BLACK" "I"
            ;;
        visual|viopp)
            prompt_right_segment "$COLOR_VI_MODE_VISUAL" "$RUNIC_BLACK" "V"
            ;;
    esac
}

# Tmux/screen window indicator
prompt_tmux() {
    if [[ -n "$TMUX" ]]; then
        local pane=$(tmux display-message -p '#W-#I' 2>/dev/null)
        if [[ -n "$pane" ]]; then
            prompt_right_segment "$RUNIC_WHITE" "$RUNIC_BLACK" "$pane"
        fi
    elif [[ -n "$WINDOW" ]]; then
        # Screen support
        prompt_right_segment "$RUNIC_WHITE" "$RUNIC_BLACK" "scr:$WINDOW"
    fi
}

# ===========================
# Prompt character
# ===========================
prompt_char() {
    if [[ $UID -eq 0 ]]; then
        echo '#'
    else
        echo 'ᛝ'
    fi
}

# ===========================
# Build prompts
# ===========================

build_left_prompt() {
    local retval=$?
    local current_user=$(whoami)
    local prompt_char_symbol=$(prompt_char)
    local pwd_display="${PWD/#$HOME/⌁}"

    CURRENT_BG='NONE'

    if [[ $UID -eq 0 ]]; then
        # Superuser prompt - top line
        echo -n "%F{$RUNIC_RED}╭─%f"
        prompt_segment "$RUNIC_BLUE" "$RUNIC_BLACK" "$current_user"
        prompt_ssh
        prompt_segment "$RUNIC_ORANGE" "$RUNIC_BLACK" "%m"
        prompt_segment "$RUNIC_LIMEGREEN" "$RUNIC_BLACK" "$pwd_display"
        (( $+commands[hg] )) && prompt_hg
        (( $+commands[git] )) && prompt_git
        [[ "$THEME_SVN_PROMPT_ENABLED" = "yes" ]] && (( $+commands[svn] )) && prompt_svn
        prompt_virtual_env
        echo

        # Superuser prompt - bottom line
        echo -n "%F{$RUNIC_RED}╰──%f"
        prompt_status_left
        if [[ $retval -ne 0 ]]; then
            prompt_segment "$RUNIC_RED" "$RUNIC_BLACK" "$prompt_char_symbol"
        else
            prompt_segment "$RUNIC_TURQUOISE" "$RUNIC_BLACK" "$prompt_char_symbol"
        fi
    else
        # Normal user prompt - top line
        echo -n "%F{$RUNIC_PURPLE}╭─%f"
        prompt_segment "$RUNIC_BLUE" "$RUNIC_BLACK" "$current_user"
        prompt_ssh
        prompt_segment "$RUNIC_ORANGE" "$RUNIC_BLACK" "%m"
        prompt_segment "$RUNIC_YELLOW" "$RUNIC_TURQUOISE" "$pwd_display"
        (( $+commands[hg] )) && prompt_hg
        (( $+commands[git] )) && prompt_git
        [[ "$THEME_SVN_PROMPT_ENABLED" = "yes" ]] && (( $+commands[svn] )) && prompt_svn
        prompt_virtual_env
        echo

        # Normal user prompt - bottom line
        echo -n "%F{$RUNIC_PURPLE}╰──%f"
        prompt_status_left
        if [[ $retval -ne 0 ]]; then
            prompt_segment "$RUNIC_RED" "$RUNIC_BLACK" "$prompt_char_symbol"
        else
            prompt_segment "$RUNIC_TURQUOISE" "$RUNIC_BLACK" "$prompt_char_symbol"
        fi
    fi

    echo -n ' '
}

build_right_prompt() {
    local retval=$RUNIC_LAST_EXIT_CODE
    local cmd_duration=${RUNIC_CMD_DURATION:-0}

    prompt_status_right

    # Exit code indicator
    if [[ $retval -ne 0 ]]; then
        prompt_right_segment "$RUNIC_BLACK" "$COLOR_STATUS_NONZERO_STR" "✘"
    fi

    # Exit code
    local code_color
    if [[ $retval -ne 0 ]]; then
        code_color="$RUNIC_RED"
    else
        code_color="$RUNIC_LIMEGREEN"
    fi
    prompt_right_segment "$code_color" "$RUNIC_BLACK" "$retval"

    # Command duration (if >= 5 seconds or tracked)
    if [[ $cmd_duration -ge 5000 ]]; then
        local time_color="$RUNIC_ORANGE"
        prompt_right_segment "$time_color" "$RUNIC_BLACK" "$(print_duration $cmd_duration)"
    elif [[ $cmd_duration -gt 0 ]]; then
        local time_color="$RUNIC_BLUE"
        prompt_right_segment "$time_color" "$RUNIC_BLACK" "$(print_duration $cmd_duration)"
    fi

    # Tmux/screen indicator
    prompt_tmux

    # Vi mode indicator
    prompt_vi_mode
}

# ===========================
# Hooks for command timing
# ===========================

# Store command start time
runic_preexec() {
    RUNIC_CMD_START=$(($(date +%s%N)/1000000))
}

# Calculate command duration
runic_precmd() {
    RUNIC_LAST_EXIT_CODE=$?
    if [[ -n "$RUNIC_CMD_START" ]]; then
        local now=$(($(date +%s%N)/1000000))
        RUNIC_CMD_DURATION=$((now - RUNIC_CMD_START))
        unset RUNIC_CMD_START
    else
        RUNIC_CMD_DURATION=0
    fi
}

# ===========================
# Vi mode refresh
# ===========================
zle-keymap-select() {
    zle reset-prompt
}
zle -N zle-keymap-select

zle-line-init() {
    zle reset-prompt
}
zle -N zle-line-init

# ===========================
# Setup hooks
# ===========================
autoload -Uz add-zsh-hook
add-zsh-hook preexec runic_preexec
add-zsh-hook precmd runic_precmd

# ===========================
# Set the prompts
# ===========================
setopt PROMPT_SUBST
PROMPT='$(build_left_prompt)'
RPROMPT='$(build_right_prompt)'

# Disable default virtualenv prompt modification
export VIRTUAL_ENV_DISABLE_PROMPT=1

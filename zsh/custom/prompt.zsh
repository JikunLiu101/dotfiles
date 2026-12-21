# Our own prompt (ZSH_THEME is empty). No oh-my-zsh theme shows the kube context
# and AWS profile colored by environment.

# Segment markers. Each ends with its separator, so "${_pi_git}main" reads "<logo> main" or "git:main".
# Official logos from Nerd Fonts (https://www.nerdfonts.com/cheat-sheet) where the terminal
# can show them: Ghostty has them built in; iTerm2, VS Code and IntelliJ use the
# Symbols Nerd Font Mono font (Brewfile) as their fallback font. Other terminals, such as
# the Claude desktop app or Apple Terminal, get text labels. Override in ~/.zshrc.local
# with ZSH_PROMPT_NERD_FONT=1 (logos) or 0 (labels).
if [[ ${ZSH_PROMPT_NERD_FONT:-auto} == 1 ]] || [[ ${ZSH_PROMPT_NERD_FONT:-auto} == auto &&
      ( $TERM_PROGRAM == (ghostty|iTerm.app|vscode) || $TERMINAL_EMULATOR == JetBrains-JediTerm ) ]]; then
  _pi_git=$'\ue702 '        # nf-dev-git
  _pi_py=$'\ue73c '         # nf-dev-python
  _pi_k8s=$'\U000f10fe '    # nf-md-kubernetes
  _pi_aws=$'\ue7ad '        # nf-dev-aws
  _pi_jobs=$'\uf085 '       # nf-fa-gears
  _pi_time=$'\U000f051b '   # nf-md-timer_outline
else
  _pi_git='git:' _pi_py='py:' _pi_k8s='k8s:' _pi_aws='aws:' _pi_jobs='jobs:' _pi_time='took '
fi

# Git: branch, plus yellow ● for unstaged and green + for staged changes
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr ' %F{yellow}●%f'
zstyle ':vcs_info:git:*' stagedstr ' %F{green}+%f'
# Two messages: the branch (cut by _prompt_fit when line 1 is too wide) and the markers.
zstyle ':vcs_info:git:*' formats '%b' '%u%c'
zstyle ':vcs_info:git:*' actionformats '%b|%a' '%u%c'

# Line 1 shows the venv here, so stop activate scripts adding "(.venv) " before
# the prompt, which lands on a line of its own because PROMPT starts with a newline.
export VIRTUAL_ENV_DISABLE_PROMPT=1

# Kube context (plus its namespace unless default) and AWS profile, read from
# files only (no kubectl call). Set ZSH_KUBE_CTX_STRIP in ~/.zshrc.local to drop
# a common context prefix. prod/external are red, uat yellow, others green.
_env_color() {
  case $1 in
    *prod*|*external*) print -n red ;;
    *uat*) print -n yellow ;;
    *) print -n green ;;
  esac
}
# Sets _kube_ctx_cache and _kube_ns_cache from the kubeconfig file $1.
# A small line scan of the contexts list, enough for files kubectl writes.
_kube_read_cfg() {
  local line ctx= ns= name= block_ns= in_ctx=0
  local -a lines=( ${(f)"$(<$1)"} )
  ctx=${${(M)lines:#current-context:*}#current-context: }
  ctx=${${ctx#[\"\']}%[\"\']}
  for line in $lines; do
    if [[ $line == contexts:* ]]; then in_ctx=1; continue; fi
    (( in_ctx )) || continue
    [[ $line == [^\ -]* ]] && break          # next top-level key ends the list
    if [[ $line == -* ]]; then                # "- " starts the next context
      [[ $name == $ctx ]] && ns=$block_ns
      name= block_ns=
      line=" ${line#-}"
    fi
    case $line in
      (*" namespace: "*) block_ns=${${${line#*namespace: }#[\"\']}%[\"\']} ;;
      (*" name: "*) name=${${${line#*name: }#[\"\']}%[\"\']} ;;
    esac
  done
  [[ $name == $ctx ]] && ns=$block_ns
  _kube_ctx_cache=$ctx _kube_ns_cache=$ns
}
_kube_ctx_cache= _kube_ns_cache= _kube_ctx_mtime=
_prompt_env() {
  local cfg=${KUBECONFIG%%:*}; cfg=${cfg:-$HOME/.kube/config}
  local env_info= ctx= mtime= venv=
  # Python venv (venv, uv, poetry): logo and the venv's name. Outside the venv's own
  # project, a generic name like .venv gets its project folder in front
  # (project/.venv), so a venv left active in another project stands out.
  if [[ -n $VIRTUAL_ENV ]]; then
    venv=${VIRTUAL_ENV_PROMPT:-${VIRTUAL_ENV:t}}
    venv=${${${venv% }#\(}%\)}   # older venvs set "(name) "
    if [[ $venv == (.venv|venv|env|.env) && $PWD/ != ${VIRTUAL_ENV:h}/* ]]; then
      venv=${VIRTUAL_ENV:h:t}/$venv
    fi
    # Orange #e8590c: blue is the path, red/yellow/green mean environment levels.
    # Redder than 256-color orange, which is close to Catppuccin Latte's amber yellow.
    env_info+=" %F{#e8590c}${_pi_py}${venv//\%/%%}%f"
  fi
  if [[ -r $cfg ]]; then
    zmodload -F zsh/stat b:zstat 2>/dev/null
    mtime=$(zstat +mtime -- $cfg 2>/dev/null)
    if [[ $mtime != $_kube_ctx_mtime ]]; then
      _kube_ctx_mtime=$mtime
      _kube_read_cfg $cfg
    fi
    ctx=${_kube_ctx_cache##*/}
    ctx=${ctx#${ZSH_KUBE_CTX_STRIP:-}}
    local ns=$_kube_ns_cache
    [[ -n $ctx ]] && env_info+=" %F{$(_env_color $ctx)}${_pi_k8s}$ctx${${ns:#default}:+/$ns}%f"
  fi
  [[ -n $AWS_PROFILE ]] && env_info+=" %F{$(_env_color $AWS_PROFILE)}${_pi_aws}$AWS_PROFILE%f"
  # Background or suspended jobs (a forgotten Ctrl-Z, a port-forward left running)
  env_info+="%(1j. %F{yellow}${_pi_jobs}%j%f.)"
  _prompt_env_info=$env_info
}

# When a command takes 3s or more, print a dim "<timer icon> 5s" line right after its output,
# so the time sits with the command it belongs to.
zmodload zsh/datetime
_cmd_start=
_prompt_preexec() { _cmd_start=$EPOCHREALTIME }
_prompt_precmd() {
  # Stop the clock first, so vcs_info (git status) isn't counted as command time
  local -F elapsed=0
  [[ -n $_cmd_start ]] && elapsed=$(( EPOCHREALTIME - _cmd_start ))
  _cmd_start=
  vcs_info
  _prompt_env
  _prompt_fit
  if (( elapsed >= 3 )); then
    local -i secs=$(( elapsed + 0.5 ))   # round, not truncate
    local took="${secs}s"
    (( secs >= 60 )) && took="$((secs / 60))m$((secs % 60))s"
    print -P "%F{8}${_pi_time}$took%f"
  fi
}
add-zsh-hook preexec _prompt_preexec
add-zsh-hook precmd _prompt_precmd

# REPLY = display width of prompt string $1 (escapes removed, wide chars counted)
_prompt_width() {
  local zero='%([BSUbfksu]|([FK]|){*})'
  REPLY=${(m)#${(S%%)1//$~zero/}}
}

# Build line 1 into _prompt_line1. When it is wider than the terminal, shrink it
# step by step until it fits: 1. middle folders of the path to their first letter,
# 2. drop the user name (kept over SSH), 3. the path to its last folder, 4. cut the
# branch name. Environment markers (venv, kube, AWS, jobs) are never cut.
_prompt_fit() {
  local user=$_prompt_user dir=${(%):-%~} branch=$vcs_info_msg_0_ line part
  local -i max=$(( COLUMNS - 1 )) step over=0 keep
  for step in 0 1 2 3 4; do
    case $step in
      1) local -a parts=( ${(s:/:)dir} ) short=()
         for part in $parts[1,-2]; do
           case $part in
             ('~'*) short+=$part ;;          # ~ and named dirs stay whole
             (.*) short+=${part[1,2]} ;;     # .config -> .c
             (*) short+=${part[1]} ;;
           esac
         done
         dir=${dir%%[^/]*}${(j:/:)short}${short:+/}$parts[-1] ;;
      2) [[ -z $SSH_CONNECTION ]] && user= ;;
      3) dir=${dir:t} ;;
      4) keep=$(( $#branch - over - 1 )); (( keep < 10 )) && keep=10
         (( $#branch > keep )) && branch="${branch[1,keep]}…" ;;
    esac
    line="${user:+$user }%F{blue}%B${dir//\%/%%}%b%f"
    [[ -n $branch ]] && line+=" %F{magenta}${_pi_git}$branch%f$vcs_info_msg_1_"
    line+=$_prompt_env_info
    _prompt_width $line
    over=$(( REPLY - max ))
    (( over <= 0 )) && break
  done
  _prompt_line1=$line
}

# Line 1: user (@host over SSH), path, git, Python venv, kube context, AWS profile, jobs.
# Line 2: green %; after a failure, red with the exit code, e.g. [127] %. Right side: the time.
_prompt_user='%F{cyan}%n%f'
[[ -n $SSH_CONNECTION ]] && _prompt_user+='%F{cyan}@%m%f'
setopt PROMPT_SUBST
PROMPT=$'\n''${_prompt_line1}'$'\n''%(?.%F{green}.%F{red}[%?] )%#%f '
RPROMPT='%F{8}%*%f'

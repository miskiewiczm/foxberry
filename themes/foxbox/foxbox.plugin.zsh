# foxbox: the prompt in a rounded box with a soft shadow, like the windows in the Foxberry
# showcase. The terminal draws the box with the kitty graphics protocol (Ghostty, kitty, Rex);
# the text is an ordinary Starship prompt printed over it. Part of Foxberry, MIT license.
#
#   source this file at the end of .zshrc, after: eval "$(starship init zsh)"
#   foxbox on | off | status | doctor | help
#
# Configuration, all optional (zstyle, set before or after sourcing):
#   zstyle ':foxbox:' terminals ghostty kitty rex        where to run ($TERM_PROGRAM; kitty also by $TERM)
#   zstyle ':foxbox:' starship-config ~/my-box.toml      default: starship.toml next to this file
#   zstyle ':foxbox:' palettes foxbox_dark foxbox_light  palette names for the two variants
#   zstyle ':foxbox:light' paper '#F3F5F9'               also: border, shadow, shadow-alpha; and ':foxbox:dark'
# Variant: $FOXBOX_VARIANT, else $FOXBERRY_VARIANT (set by Foxberry's variant switch;
# the older $NORD_VARIANT works too), else light.
# FOXBOX_FORCE=1 skips the terminal check.
#
# How it works. The prompt has two parts. The second line (the ❯) is an ordinary PROMPT, and zsh
# redraws it as it likes. The first line, with the box, is only printed when foxbox says so: with
# a new prompt and after a resize. zsh does not know about that line. If it were part of the
# PROMPT, every narrower window would wrap it, zsh would go up too few lines to redraw it, and
# each resize (a Mac waking up sends several) would leave one more copy on the screen.
#
# After a resize foxbox waits until the size settles, goes up over the old first line, which the
# terminal has wrapped to a known number of rows, and prints it again with a box of the new width.
#
# render.py draws the box and its shadow as one image, two lines high and as wide as the window. It
# is sent once and then only placed, under the cell backgrounds (z < -1073741824). Every prompt has
# its own placement id (p=), so its box can be replaced without touching the earlier ones. The image
# is sent again only when it is gone (clear, reset, Ctrl-L).

typeset -g FOXBOX_DIR=${${(%):-%x}:A:h}
typeset -g _foxbox_state=${XDG_STATE_HOME:-$HOME/.local/state}/foxbox/enabled
typeset -gi _foxbox_active=0
typeset -gA _foxbox_held        # key -> 1 for every image the terminal holds
typeset -g  _foxbox_made=""     # variant, columns and lines the current image was made for
typeset -g  _foxbox_key="" _foxbox_file=""
typeset -gi _foxbox_image=0     # its image id
typeset -gi _foxbox_place_id=$(( ($$ % 40000) * 50000 ))   # one per prompt, distinct between shells
typeset -g  _foxbox_placed=""   # the sequence that removes the box of the current prompt
typeset -gi _foxbox_top=1       # the next prompt starts at the top: no blank line above it
typeset -g  _foxbox_saved_config="" _foxbox_saved_prompt=""
typeset -g  _foxbox_head="" _foxbox_tail=""  # the two parts of the prompt; see _foxbox_template
typeset -g  _foxbox_line=""     # the text of the first line, ready to print
typeset -gi _foxbox_width=0     # its width in cells, without the blanks at its end
typeset -gi _foxbox_waiting=0 _foxbox_bell=-1  # a timer is running; the pipe it rings
typeset -gF _foxbox_resized=0   # when the last resize came

# redraw=0: the terminal must not clear the prompt on a resize by itself, foxbox does it
typeset -g _foxbox_template=$'%{\e]133;A;redraw=0\a$_foxbox_head%}$_foxbox_tail'

zmodload zsh/datetime zsh/system
autoload -Uz add-zsh-hook

_foxbox_get_variant() {
  REPLY=${FOXBOX_VARIANT:-${FOXBERRY_VARIANT:-${NORD_VARIANT:-light}}}
  [[ $REPLY == (light|dark) ]] || REPLY=light
}

_foxbox_supported() {
  emulate -L zsh
  [[ -z $TMUX && $TERM != (screen|tmux)* ]] || return 1   # they do not pass the images through
  [[ -n $FOXBOX_FORCE ]] && return 0
  local -a terms
  # Rex is built on libghostty, so it draws the images as Ghostty does
  zstyle -a ':foxbox:' terminals terms || terms=(ghostty kitty rex)
  # KITTY_WINDOW_ID alone is not enough: a terminal started from a kitty shell inherits it
  (( ${terms[(I)kitty]} )) && [[ $TERM == xterm-kitty || ( -n $KITTY_WINDOW_ID && -z $TERM_PROGRAM ) ]] && return 0
  [[ -n $TERM_PROGRAM ]] && (( ${terms[(I)$TERM_PROGRAM]} ))
}

# REPLY = the Starship config for a variant: a copy of the box config with the palette line
# set; made again whenever the source file changes (its date is copied to compare)
_foxbox_starship_config() {
  emulate -L zsh
  local src dst
  zstyle -s ':foxbox:' starship-config src || src=$FOXBOX_DIR/starship.toml
  src=${~src}
  local -a palettes
  zstyle -a ':foxbox:' palettes palettes || palettes=(foxbox_dark foxbox_light)
  local name=${palettes[1]}
  [[ $1 == light ]] && name=${palettes[2]}
  dst=${XDG_CACHE_HOME:-$HOME/.cache}/foxbox/starship-$1.toml
  if [[ ! -f $dst || $src -nt $dst || $src -ot $dst ]]; then
    mkdir -p ${dst:h} && sed "s/^palette = .*/palette = '$name'/" $src >| $dst && touch -r $src $dst
  fi
  REPLY=$dst
}

_foxbox_fail() {
  print -u2 "foxbox: $1; off in this shell (see: foxbox doctor)"
  _foxbox_disable
}

# make the image for the variant and the window (render.py caches it) and send it if it is new
_foxbox_render() {
  emulate -L zsh
  local REPLY key value out
  _foxbox_get_variant
  local variant=$REPLY
  local made="$variant $COLUMNS $LINES"
  if [[ $made != $_foxbox_made ]]; then
    local -a args=(--variant $variant)
    for key in paper border shadow shadow-alpha; do
      zstyle -s ":foxbox:$variant" $key value && args+=(--$key $value)
    done
    out=$(command python3 $FOXBOX_DIR/render.py $args 2>&1)
    case $? in
      0) ;;
      3) _foxbox_fail "the terminal does not report its cell size in pixels"; return 1 ;;
      *) _foxbox_fail "render.py failed: ${out:-no output}"; return 1 ;;
    esac
    local -a f=(${=out})   # key file image-id
    _foxbox_key=$f[1] _foxbox_file=$f[2] _foxbox_image=$f[3]
    _foxbox_made=$made
  fi
  if (( ! ${+_foxbox_held[$_foxbox_key]} )); then
    print -rn -- "$(<$_foxbox_file)" > /dev/tty
    _foxbox_held[$_foxbox_key]=1
  fi
}

# the text of the prompt from Starship: all but the last line goes in the box
_foxbox_text() {
  emulate -L zsh -o extended_glob
  local REPLY text plain
  _foxbox_get_variant
  _foxbox_starship_config $REPLY
  export STARSHIP_CONFIG=$REPLY
  text=${(e)_foxbox_saved_prompt}
  _foxbox_tail=${text##*$'\n'}
  _foxbox_line=${(%%)${text%$'\n'*}}
  # no blanks at the end: whether they wrap with the line depends on the terminal
  while [[ $_foxbox_line == (#b)(*)($'\e['[0-9\;]#m) ]]; do _foxbox_line=$match[1]; done
  _foxbox_line=${_foxbox_line%%[[:blank:]]##}$'\e[0m'
  plain=${_foxbox_line//$'\e['[0-9\;]#m}
  _foxbox_width=${(m)#plain}
  # it fits the window; a locale without UTF-8 would count bytes
  (( _foxbox_width > COLUMNS )) && _foxbox_width=$COLUMNS
}

# REPLY = the sequence that prints the first line and its box, from the start of that line, and
# ends at the start of the next one. The step down is ESC D, not a newline: zsh counts newlines
# in the prompt even inside %{ %}, and would then go up one line too many to redraw it.
_foxbox_first_line() {
  emulate -L zsh
  local -i id=$_foxbox_place_id
  REPLY="$_foxbox_line"$'\r\eD'
  _foxbox_placed=""
  (( COLUMNS >= 14 && _foxbox_image )) || return 0
  local e=$'\e' st=$'\e\\'
  REPLY+="${e}[A${e}_Ga=p,i=$_foxbox_image,p=$id,c=$COLUMNS,r=2,z=-1073741825,C=1,q=2$st${e}[B"$'\r'
  _foxbox_placed="${e}_Ga=d,d=i,i=$_foxbox_image,p=$id,q=2$st"
}

_foxbox_precmd() {
  emulate -L zsh
  (( _foxbox_active )) || return 0
  local REPLY
  _foxbox_render || return 0
  # Starship or another plugin may set PROMPT again: take the new one
  if [[ $PROMPT != *'$_foxbox_head'* ]]; then
    _foxbox_saved_prompt=$PROMPT
    PROMPT=$_foxbox_template
  fi
  _foxbox_text
  # zsh has filled this line with blanks (PROMPT_SP), which would wrap in a narrower window
  print -n '\e[K' > /dev/tty
  # a blank line between prompts (add_newline is off in the box config)
  (( _foxbox_top )) || print > /dev/tty
  _foxbox_top=0
  (( _foxbox_place_id++ ))
  _foxbox_first_line
  _foxbox_head=${REPLY//\%/%%}
}

# Draw the whole prompt now, and from then on let zsh redraw only its last line. zsh keeps the
# expanded prompt and prints it again from that line, for example after the fzf-tab menu: with the
# first line still in it, every such redraw would add one more copy of the box.
_foxbox_line_init() {
  [[ $CONTEXT == start && -n $_foxbox_head ]] || return 0
  zle -R
  _foxbox_head=""
  zle .reset-prompt
}

# clear and reset wipe the screen and, with it, the images: send them again, start at the top
_foxbox_preexec() {
  emulate -L zsh
  (( _foxbox_active )) || return 0
  local -a words=(${(z)3})   # $3: the command with aliases expanded
  if [[ ${words[1]:t} == (clear|reset) ]]; then
    _foxbox_held=() _foxbox_top=1
  fi
}

# print the first line again, from inside zle. $1: what to print before it, from the start of the
# last line. reset-prompt goes to that place by itself, wherever the cursor is in the command.
_foxbox_redraw() {
  emulate -L zsh
  local REPLY
  local before=$1$_foxbox_placed
  _foxbox_first_line
  _foxbox_head=${${:-$before$REPLY}//\%/%%}
  zle .reset-prompt
  zle -R
  # zsh keeps the expanded prompt for later: leave it without the first line
  _foxbox_head=""
  zle .reset-prompt
}

# A resize: wait for the size to settle. Dragging the window or waking the Mac sends many.
_foxbox_winch() {
  emulate -L zsh
  (( _foxbox_active && _foxbox_bell >= 0 )) && zle || return 0
  _foxbox_resized=$EPOCHREALTIME
  (( _foxbox_waiting )) || _foxbox_wait
}

_foxbox_wait() {
  _foxbox_waiting=1
  ( command sleep 0.12; print -n x >&$_foxbox_bell ) &!
}

# The timer rings a pipe that zle has watched since the start: zle, waiting for a key, does not
# notice a descriptor added meanwhile.
_foxbox_open_bell() {
  emulate -L zsh
  (( _foxbox_bell >= 0 )) && return 0
  local pipe=${TMPDIR:-/tmp}/foxbox-$$-$RANDOM
  command mkfifo -m 600 $pipe || return 1
  sysopen -rw -o cloexec -u _foxbox_bell $pipe
  command rm -f -- $pipe
  (( _foxbox_bell >= 0 )) && zle -F -w $_foxbox_bell _foxbox_settled
}

_foxbox_settled() {
  emulate -L zsh
  local ring
  sysread -i $_foxbox_bell -t 0 ring
  _foxbox_waiting=0
  (( _foxbox_active )) || return 0
  if (( EPOCHREALTIME - _foxbox_resized < 0.1 )); then
    _foxbox_wait
    return 0
  fi
  # at the continuation prompt the box is an unknown number of lines up
  [[ $CONTEXT == start ]] || return 0
  # the terminal has wrapped the old line to this many rows
  local -i up=$(( (_foxbox_width + COLUMNS - 1) / COLUMNS ))
  (( up < 1 )) && up=1
  _foxbox_render || return 0
  _foxbox_text
  _foxbox_redraw $'\e['$up$'A\r\e[J'
}

# Ctrl-L: clear, send the images again and print the whole prompt at the top
_foxbox_clear_screen() {
  emulate -L zsh
  if (( ! _foxbox_active )) || [[ $CONTEXT != start ]]; then
    zle _foxbox_orig_clear_screen
    return
  fi
  zle -R
  print -rn -- ${terminfo[clear]:-$'\e[H\e[2J'} > /dev/tty
  _foxbox_held=()
  _foxbox_render || return 0
  _foxbox_text
  _foxbox_redraw $'\e[H'
}

_foxbox_enable() {
  (( _foxbox_active )) && return 0
  if ! _foxbox_supported; then
    print -u2 "foxbox: needs a terminal with the kitty graphics protocol (Ghostty, kitty, Rex), outside tmux; see: foxbox doctor"
    return 1
  fi
  _foxbox_active=1 _foxbox_made="" _foxbox_top=0
  _foxbox_saved_config=$STARSHIP_CONFIG
  add-zsh-hook precmd _foxbox_precmd
  add-zsh-hook preexec _foxbox_preexec
  if [[ -o interactive ]]; then
    autoload -Uz add-zle-hook-widget
    add-zle-hook-widget line-init _foxbox_line_init
    zle -N _foxbox_settled
    _foxbox_open_bell
    # keep a TRAPWINCH that was there before
    if [[ $functions[TRAPWINCH] != *_foxbox_winch* ]]; then
      (( ${+functions[TRAPWINCH]} )) && functions -c TRAPWINCH _foxbox_orig_winch
      TRAPWINCH() {
        (( ${+functions[_foxbox_orig_winch]} )) && _foxbox_orig_winch "$@"
        _foxbox_winch
        return 0
      }
    fi
  fi
  # wrap whatever clear-screen is now (the builtin or another plugin's widget)
  if [[ -o interactive ]] && (( ! ${+widgets[_foxbox_orig_clear_screen]} )); then
    zle -A clear-screen _foxbox_orig_clear_screen
    zle -N clear-screen _foxbox_clear_screen
  fi
}

_foxbox_disable() {
  _foxbox_active=0
  add-zsh-hook -d precmd _foxbox_precmd
  add-zsh-hook -d preexec _foxbox_preexec
  [[ $PROMPT == *'$_foxbox_head'* ]] && PROMPT=$_foxbox_saved_prompt
  # the terminal may clear the prompt on a resize again
  [[ -o interactive ]] && print -rn -- $'\e]133;A;redraw=1\a\e]133;C\a' > /dev/tty
  _foxbox_head="" _foxbox_tail=""
  if (( ${+widgets[_foxbox_orig_clear_screen]} )); then
    zle -A _foxbox_orig_clear_screen clear-screen
    zle -D _foxbox_orig_clear_screen
  fi
  # the previous prompt config; with Foxberry, the variant switch knows the one for the variant
  if (( ${+functions[_fb_apply]} )); then
    _fb_apply
  elif (( ${+functions[_nord_apply]} )); then
    _nord_apply
  elif [[ -n $_foxbox_saved_config ]]; then
    export STARSHIP_CONFIG=$_foxbox_saved_config
  else
    unset STARSHIP_CONFIG
  fi
}

_foxbox_doctor() {
  emulate -L zsh
  local ok='\e[32m✓\e[0m' no='\e[31m✗\e[0m' size py REPLY
  print -P "%Bfoxbox doctor%b"
  print "  terminal      TERM_PROGRAM=${TERM_PROGRAM:-?} TERM=$TERM${KITTY_WINDOW_ID:+ (kitty)}"
  if _foxbox_supported; then print "  $ok supported terminal"
  else print "  $no not a supported terminal (or inside tmux); zstyle ':foxbox:' terminals …, or FOXBOX_FORCE=1"; fi
  py=$(command -v python3)
  if [[ -n $py ]]; then print "  $ok python3: $py ($(command python3 -V 2>&1))"
  else print "  $no python3 not found"; fi
  if size=$(command python3 $FOXBOX_DIR/render.py --probe 2>/dev/null); then
    local -a s=(${=size})
    print "  $ok window ${s[1]}x${s[2]} cells, cell ${s[3]}x${s[4]} px"
  else
    print "  $no the terminal does not report its size in pixels (TIOCGWINSZ)"
  fi
  (( ${+commands[starship]} )) && print "  $ok starship: $(starship --version | head -1)" || print "  $no starship not found"
  _foxbox_get_variant
  print "  variant       $REPLY"
  _foxbox_starship_config $REPLY
  [[ -r $REPLY ]] && print "  $ok prompt config: $REPLY" || print "  $no prompt config missing: $REPLY"
  print "  state         $( (( _foxbox_active )) && print on || print off ) in this shell, $([[ -f $_foxbox_state ]] && print on || print off) for new shells"
  print "  images held   ${(j:, :)${(@k)_foxbox_held}:-none}"
}

foxbox() {
  case $1 in
    on)
      mkdir -p ${_foxbox_state:h} && : >| $_foxbox_state
      _foxbox_enable && print "foxbox: on (also in new shells)" ;;
    off)
      rm -f -- $_foxbox_state
      _foxbox_disable
      print "foxbox: off (also in new shells)" ;;
    status)
      print "foxbox: $( (( _foxbox_active )) && print on || print off ), $(( ${#_foxbox_held} )) images held" ;;
    doctor)
      _foxbox_doctor ;;
    *)
      print "usage: foxbox on | off | status | doctor"
      print "  on/off   turn the boxed prompt on or off, here and in new shells"
      print "  doctor   check the terminal, python3, starship and the prompt config" ;;
  esac
}

# on in new shells after `foxbox on`; quietly skipped where the terminal cannot draw it
[[ -o interactive && -f $_foxbox_state ]] && _foxbox_supported && _foxbox_enable

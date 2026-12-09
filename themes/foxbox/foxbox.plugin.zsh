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
# Variant: $FOXBOX_VARIANT, else $NORD_VARIANT (set by Foxberry's nord-variant.zsh), else light.
# FOXBOX_FORCE=1 skips the terminal check.
#
# How it works. render.py draws four images at the real cell size: a left cap, a middle as wide
# as the window, a right cap and a shadow as wide as the box. They are sent once and then only placed, before
# every prompt: the box on the first prompt line, the shadow on the second. The box lies under
# the cell backgrounds (z < -1073741824) and the shadow under the text (z = -1); a placement
# takes no room and does not move the cursor (C=1), so the prompt is laid out as without them.
# The images are sent again only when they change (variant, cell size, width) or are gone
# (clear, reset, Ctrl-L): sending an image under an id the terminal holds deletes all its
# placements, which would strip the boxes from earlier prompts.

typeset -g FOXBOX_DIR=${${(%):-%x}:A:h}
typeset -g _foxbox_state=${XDG_STATE_HOME:-$HOME/.local/state}/foxbox/enabled
typeset -gi _foxbox_active=0
typeset -gA _foxbox_held        # image slot -> key of the image the terminal holds there
typeset -g  _foxbox_variant=""  # variant, columns and lines the current images were made for
typeset -gi _foxbox_cols=0 _foxbox_lines=0
typeset -g  _foxbox_base_file="" _foxbox_mid_file=""
typeset -gi _foxbox_mid=0 _foxbox_shadow=0  # image ids of the middle and the shadow for the current width
typeset -gi _foxbox_top=1       # the next prompt starts at the top: no blank line above it
typeset -g  _foxbox_saved_config=""

# image ids, as in render.py
typeset -gi _FOXBOX_LEFT=0x0F0B0001 _FOXBOX_RIGHT=0x0F0B0002

autoload -Uz add-zsh-hook

_foxbox_get_variant() {
  REPLY=${FOXBOX_VARIANT:-${NORD_VARIANT:-light}}
  [[ $REPLY == (light|dark) ]] || REPLY=light
}

_foxbox_supported() {
  emulate -L zsh
  [[ -z $TMUX && $TERM != (screen|tmux)* ]] || return 1   # they do not pass the images through
  [[ -n $FOXBOX_FORCE ]] && return 0
  local -a terms
  # Rex is built on libghostty, so it draws the images as Ghostty does
  zstyle -a ':foxbox:' terminals terms || terms=(ghostty kitty rex)
  (( ${terms[(I)kitty]} )) && [[ $TERM == xterm-kitty || -n $KITTY_WINDOW_ID ]] && return 0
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

# send one transmission unless the terminal already holds exactly that image in that slot
_foxbox_send() { # slot key file
  [[ ${_foxbox_held[$1]} == $2 ]] && return 0
  print -rn -- "$(<$3)" > /dev/tty
  _foxbox_held[$1]=$2
}

# make the images for the variant and the window (render.py caches them) and send what is new
_foxbox_render() {
  emulate -L zsh
  local -a args=(--variant $1)
  local key value out
  for key in paper border shadow shadow-alpha; do
    zstyle -s ":foxbox:$1" $key value && args+=(--$key $value)
  done
  out=$(command python3 $FOXBOX_DIR/render.py $args 2>&1)
  case $? in
    0) ;;
    2) _foxbox_fail "the terminal does not report its cell size in pixels"; return 1 ;;
    *) _foxbox_fail "render.py failed: ${out:-no output}"; return 1 ;;
  esac
  local -a f=(${=out})   # base-key base-file mid-key mid-file mid-id shadow-id
  _foxbox_send base $f[1] $f[2]
  _foxbox_send $f[5] $f[3] $f[4]
  _foxbox_base_file=$f[2] _foxbox_mid_file=$f[4] _foxbox_mid=$f[5] _foxbox_shadow=$f[6]
  _foxbox_variant=$1 _foxbox_cols=$COLUMNS _foxbox_lines=$LINES
}

# the box on the current line and the shadow on the next one; the cursor ends where it began
_foxbox_place() {
  emulate -L zsh
  local -i w=$(( COLUMNS - 2 )) under=-1073741825
  (( w >= 12 && _foxbox_mid )) || return 0
  local p='\e_Ga=p,i=%d,c=%d,r=1,z=%d,C=1,q=2\e\\'
  printf "\r\e[1C$p\e[1C$p\e[$(( w - 2 ))C$p\r\e[B\e[1C$p\r\e[A" \
    $_FOXBOX_LEFT 1 $under  $_foxbox_mid $(( w - 2 )) $under  $_FOXBOX_RIGHT 1 $under \
    $_foxbox_shadow $w -1 > /dev/tty
}

_foxbox_precmd() {
  emulate -L zsh
  (( _foxbox_active )) || return 0
  local variant REPLY
  _foxbox_get_variant; variant=$REPLY
  _foxbox_starship_config $variant
  export STARSHIP_CONFIG=$REPLY
  # a new variant, width or font size (it changes the lines too) needs new images
  if [[ $variant != $_foxbox_variant ]] || (( COLUMNS != _foxbox_cols || LINES != _foxbox_lines )); then
    _foxbox_render $variant || return 0
  fi
  # a blank line between prompts (add_newline is off in the box config), then room for the
  # second prompt line (scrolling at the bottom of the screen), and back up to the first
  if (( _foxbox_top )); then
    _foxbox_top=0
    print -n '\n\e[A' > /dev/tty
  else
    print -n '\n\n\e[A' > /dev/tty
  fi
  _foxbox_place
}

# clear and reset wipe the screen and, with it, the images: send them again, start at the top
_foxbox_preexec() {
  emulate -L zsh
  (( _foxbox_active )) || return 0
  local -a words=(${(z)3})   # $3: the command with aliases expanded
  if [[ ${words[1]:t} == (clear|reset) ]]; then
    _foxbox_held=() _foxbox_variant="" _foxbox_top=1
  fi
}

# Ctrl-L: the previous clear-screen widget first, then the images again and the box under the
# prompt (save the cursor, go home, place, restore). zle buffers its output and writes the
# clear only when it redraws, after the widget, while foxbox writes to the tty at once: without
# `zle -R` the images would arrive before the clear and be wiped by it (kitty also frees them).
_foxbox_clear_screen() {
  zle _foxbox_orig_clear_screen -- "$@"
  zle -R
  emulate -L zsh
  (( _foxbox_active )) || return 0
  local REPLY
  _foxbox_held=()
  _foxbox_get_variant
  _foxbox_render $REPLY || return 0
  print -n '\e7\e[H' > /dev/tty
  _foxbox_place
  print -n '\e8' > /dev/tty
}

_foxbox_enable() {
  (( _foxbox_active )) && return 0
  if ! _foxbox_supported; then
    print -u2 "foxbox: needs a terminal with the kitty graphics protocol (Ghostty, kitty, Rex), outside tmux; see: foxbox doctor"
    return 1
  fi
  _foxbox_active=1 _foxbox_held=() _foxbox_variant="" _foxbox_top=0
  _foxbox_saved_config=$STARSHIP_CONFIG
  add-zsh-hook precmd _foxbox_precmd
  add-zsh-hook preexec _foxbox_preexec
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
  if (( ${+widgets[_foxbox_orig_clear_screen]} )); then
    zle -A _foxbox_orig_clear_screen clear-screen
    zle -D _foxbox_orig_clear_screen
  fi
  # the previous prompt config; with Foxberry, nord-variant.zsh knows the one for the variant
  if (( ${+functions[_nord_apply]} )); then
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
  print "  images held   ${(j:, :)${(@v)_foxbox_held}:-none}"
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

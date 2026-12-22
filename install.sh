#!/bin/bash
set -euo pipefail
usage="Usage: brew donowall [--check]"
if (( $# > 1 )); then echo "$usage" >&2; exit 2; fi
case "${1:-}" in
  -h|--help) echo "$usage"; exit 0 ;;
  --check) check=1 ;;
  "") check=0 ;;
  *) echo "$usage" >&2; exit 2 ;;
esac
cask=chethanrchittireddy/tap/donowall
repo=ChethanRChittireddy/DonoWall
interactive=0
top='' brick='' base='' accent='' reset='' dim=''
if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
  interactive=1
  if [[ -z ${NO_COLOR+x} ]]; then
    top=$'\033[38;5;209m'
    brick=$'\033[38;5;203m'
    base=$'\033[38;5;167m'
    if [[ ${COLORTERM:-} == truecolor || ${COLORTERM:-} == 24bit ]]; then
      top=$'\033[38;2;255;128;85m'
      brick=$'\033[38;2;244;98;69m'
      base=$'\033[38;2;215;66;47m'
    fi
    accent=$'\033[38;5;111m'
    dim=$'\033[2m'
    reset=$'\033[0m'
  fi
  printf '\n  %s▆▆▆▆▆ ▆▆▆▆▆%s  DonoWall\n  %s▆▆ ▆▆▆▆▆ ▆▆%s  %sPrivate preview%s\n  %s▆▆▆▆▆ ▆▆▆▆▆%s\n\n' \
    "$top" "$reset" "$brick" "$reset" "$dim" "$reset" "$base" "$reset"
else
  echo "DonoWall · Private preview"
fi
fail() { printf '  ! %s\n' "$*" >&2; exit 1; }
work=$(mktemp -d)
pid=''
cleanup() {
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; fi
  rm -rf "$work"
}
trap cleanup EXIT
trap 'exit 130' INT TERM
step() {
  local label=$1 frame
  shift
  "$@" >"$work/out" 2>"$work/error" &
  pid=$!
  if (( interactive )); then
    while kill -0 "$pid" 2>/dev/null; do
      for frame in ⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏; do
        kill -0 "$pid" 2>/dev/null || break
        printf '\r  %s%s%s %s' "$accent" "$frame" "$reset" "$label"
        sleep 0.09
      done
    done
    printf '\r\033[K'
  fi
  if ! wait "$pid"; then
    pid=''
    cat "$work/error" >&2
    fail "$label failed"
  fi
  pid=''
  printf '  %s✓%s %s\n' "$accent" "$reset" "$label"
}
[[ $(uname -m) == arm64 && $(uname -s) == Darwin ]] || fail "Use an Apple silicon Mac."
[[ $(sw_vers -productVersion | cut -d. -f1) -ge 14 ]] || fail "Requires macOS 14 or later."
command -v brew >/dev/null || fail "Install Homebrew first."
gh="$(brew --prefix)/bin/gh"
[[ -x "$gh" ]] || fail "Run brew install gh, then gh auth login."
step "Homebrew tap" brew info --cask --json=v2 "$cask"
version=$(plutil -extract casks.0.version raw "$work/out")
step "Private release $version" "$gh" release view "v$version" --repo "$repo" --json tagName
if (( ! check )); then
  if brew list --cask --versions donowall >/dev/null 2>&1; then
    brew upgrade --cask "$cask"
  else
    brew install --cask "$cask"
  fi
fi
app=/Applications/DonoWall.app
if [[ ! -d "$app" ]]; then
  (( check )) && { echo "  Check complete. No app in /Applications."; exit 0; }
  fail "Could not locate the app in /Applications."
fi
installed=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
step "DonoWall $installed signature" codesign --verify --deep --strict "$app"
if spctl --assess --type execute "$app" 2>/dev/null; then
  echo "  Gatekeeper accepted the app."
else
  echo "  ! Gatekeeper did not approve this copy. macOS may block launch." >&2
  exit 1
fi

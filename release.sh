#!/bin/bash
# Build a pushed DonoWall tag on the signing Mac. Default to local verification.
set -euo pipefail
cd "$(dirname "$0")"
repo=ChethanRChittireddy/DonoWall
version=${1:-}
mode=${2:---check}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && ( "$mode" == --check || "$mode" == --publish ) && $(uname -m) == arm64 ]] ||
  { echo "Usage on Apple silicon: ./release.sh 0.1.1 [--publish]" >&2; exit 1; }
tag=v$version
cask=Casks/donowall.rb
if [[ "$mode" == --publish ]]; then
  [[ -z $(git status --porcelain) && $(git branch --show-current) == main ]]
  [[ $(git remote get-url origin) == git@github.com:ChethanRChittireddy/homebrew-tap.git ]]
  [[ $(gh repo view "$repo" --json visibility -q .visibility) == PUBLIC ]]
  [[ $(gh repo view ChethanRChittireddy/homebrew-tap --json visibility -q .visibility) == PUBLIC ]]
  old=$(awk '/^  version / {gsub(/"/,"",$2); print $2}' "$cask")
  [[ "$old" != "$version" && $(printf '%s\n' "$old" "$version" | sort -V | tail -1) == "$version" ]]
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git clone --depth 1 --branch "$tag" "https://github.com/$repo.git" "$work/source"
zip=DonoWall-$version-arm64.zip
(
  cd "$work/source"
  unset TWITCH_CLIENT_ID
  [[ $(plutil -extract CFBundleShortVersionString raw mac/Info.plist) == "$version" ]]
  cargo test --manifest-path core/Cargo.toml --locked --lib
  swiftc mac/ChannelAvatars.swift scripts/test-avatars.swift -o "$work/test-avatars"
  "$work/test-avatars"
  if [[ -f scripts/test-stream-stats.swift ]]; then
    swiftc mac/StreamStats.swift scripts/test-stream-stats.swift -o "$work/test-stream-stats"
    "$work/test-stream-stats"
  fi
  ./build.sh
  app=.build/DonoWall.app
  codesign --verify --strict "$app"
  codesign -dvv "$app" 2>&1 | grep '^Authority=Apple Development:' >/dev/null
  ./scripts/test-app.sh
  ditto -c -k --keepParent --norsrc --noextattr "$app" "$work/$zip"
  cd "$work"
  shasum -a 256 "$zip" > SHA256SUMS
  ditto -x -k "$zip" unpacked
  codesign --verify --strict unpacked/DonoWall.app
  cat SHA256SUMS
)
[[ "$mode" == --publish ]] || exit 0
sha=$(awk '{print $1}' "$work/SHA256SUMS")
sed -E -e "s/^  version .*/  version \"$version\"/" -e "s/^  sha256 .*/  sha256 \"$sha\"/" "$cask" > "$work/cask.rb"
ruby -c "$work/cask.rb"
gh release create "$tag" "$work/$zip" "$work/SHA256SUMS" --verify-tag --repo "$repo" \
  --title "DonoWall $version" --generate-notes --notes "Apple silicon preview. Development signed and unnotarized. macOS may block launch."
cp "$work/cask.rb" "$cask"
git commit -m "Update DonoWall to $version" -- "$cask"
git push origin main

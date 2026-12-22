cask "donowall" do
  version "0.1.1"
  sha256 "075e74f89328a2000b467d690d4b75062031ddf85541ffaaafdc8e1010411cca"

  url "https://github.com/ChethanRChittireddy/DonoWall/releases/download/v#{version}/DonoWall-#{version}-arm64.zip"
  name "DonoWall"
  desc "Native Twitch chat client for macOS"
  homepage "https://github.com/ChethanRChittireddy/DonoWall"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "DonoWall.app"

  caveats <<~EOS
    Preview, signed for development and not notarized.
    macOS may block opening this build.
  EOS
end

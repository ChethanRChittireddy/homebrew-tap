cask "donowall" do
  version "0.1.2"
  sha256 "b16dbcb70d95d8cf4207ebe2b47914578fd73eb23e82045f3677b2988c3aeef7"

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

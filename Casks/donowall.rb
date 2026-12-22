cask "donowall" do
  version "0.1.0"
  sha256 "d3b6f84415cf0d26d581c5999e77aec58c2f7a9cf9fd32e6b34abc90bb394d6f"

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

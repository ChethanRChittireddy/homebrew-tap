cask "donowall" do
  version "0.1.0"
  sha256 "d3b6f84415cf0d26d581c5999e77aec58c2f7a9cf9fd32e6b34abc90bb394d6f"

  # Let gh handle private asset authentication. No token in the URL or cask metadata.
  private_asset = Class.new(CurlDownloadStrategy) do
    def resolve_url_basename_time_file_size(url, timeout: nil)
      [url, parse_basename(url), nil, nil, "application/zip", false]
    end

    def _fetch(url:, resolved_url:, timeout:)
      tag, asset = url.split("/").last(2)
      system_command! (HOMEBREW_PREFIX/"bin/gh").to_s, args: ["release", "download", tag,
                                   "--repo", "ChethanRChittireddy/DonoWall",
                                   "--pattern", asset, "--output", temporary_path.to_s, "--clobber"],
                            timeout: timeout
    end
  end

  url "https://github.com/ChethanRChittireddy/DonoWall/releases/download/v#{version}/DonoWall-#{version}-arm64.zip",
      using: private_asset
  name "DonoWall"
  desc "Native Twitch chat client for macOS"
  homepage "https://github.com/ChethanRChittireddy/DonoWall"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "DonoWall.app"

  caveats <<~EOS
    Private preview, signed for development and not notarized.
    macOS may block opening this build.
  EOS
end

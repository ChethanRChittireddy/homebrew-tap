# DonoWall private tap

DonoWall is a native Twitch chat client for Apple silicon Macs with macOS 14 or later. This private preview is signed for development and has not been notarized. macOS may block launch.

You need read access to both private repositories. Git uses your GitHub SSH key for this tap. The cask uses the authenticated GitHub CLI to fetch a versioned [DonoWall release](https://github.com/ChethanRChittireddy/DonoWall/releases). Homebrew verifies the archive against the SHA-256 in the cask.

## Install

Install Homebrew and run `brew install gh` first. Sign in with `gh auth login` if needed.

```sh
brew tap chethanrchittireddy/tap git@github.com:ChethanRChittireddy/homebrew-tap.git
brew install --cask chethanrchittireddy/tap/donowall
```

## Update

```sh
brew update
brew upgrade --cask chethanrchittireddy/tap/donowall
```

## Remove

```sh
brew uninstall --cask donowall
brew untap chethanrchittireddy/tap
```

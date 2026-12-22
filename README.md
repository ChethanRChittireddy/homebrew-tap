# DonoWall private tap

DonoWall is a native Twitch chat client for Apple silicon Macs with macOS 14 or later. This private preview is signed for development and has not been notarized. macOS may block launch.

You need read access to both private repositories. Git uses your GitHub SSH key for this tap. The cask uses the authenticated GitHub CLI to fetch a versioned [DonoWall release](https://github.com/ChethanRChittireddy/DonoWall/releases). Homebrew verifies the archive against the SHA-256 in the cask.

## Install

Install Homebrew and run `brew install gh` first. Sign in with `gh auth login` if needed.

```sh
brew tap chethanrchittireddy/tap git@github.com:ChethanRChittireddy/homebrew-tap.git
brew install --cask chethanrchittireddy/tap/donowall
```

## Optional terminal installer

After tapping, use the same command in Fish, Nushell, Bash and Zsh. If Homebrew asks for trust, run `brew trust --command chethanrchittireddy/tap/donowall` once to allow just this command. Homebrew handles installation, upgrades and prompts.

```sh
brew donowall --check
brew donowall
```

Use `brew donowall --check` to inspect release access and an existing app without installing or upgrading. The installer checks the default `/Applications` location. A failed Gatekeeper assessment returns a nonzero status even if installation succeeded. The installer never launches the app. Set `NO_COLOR=1` to disable color. Redirected output omits the animation.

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

## Publish a private preview

On the signing Mac, bump the version in DonoWall’s `mac/Info.plist`, commit it and push the matching tag (for example `v0.1.1`). From this tap checkout, run `./release.sh 0.1.1` for a local check. It clones the tag, runs the Rust, avatar and app tests, builds with Apple Development signing and verifies the archived app. Temporary files are removed on exit.

Run `./release.sh 0.1.1 --publish` to repeat the checks, create the private GitHub release and push the updated cask. Publishing requires a clean main branch, SSH access and an authenticated GitHub CLI. If the release succeeds and the tap push fails, finish the tap commit or push using the published checksum. Never replace an existing version’s archive.

Gatekeeper rejected the development-signed 0.1.0 preview during testing. Distribution beyond development requires a Developer ID signing and notarization workflow.

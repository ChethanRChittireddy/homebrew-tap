# DonoWall for Homebrew

[Download DonoWall](https://github.com/ChethanRChittireddy/DonoWall/releases) or install with [Homebrew](https://brew.sh) on an Apple silicon Mac running macOS 14 or later. No GitHub sign-in is needed.

> [!IMPORTANT]
> Version 0.1.0 is development-signed and unnotarized. Gatekeeper may block launch. You can also [build from source](https://github.com/ChethanRChittireddy/DonoWall/blob/main/GUIDE.md#run-from-source-on-mac).

## Install

```sh
brew tap chethanrchittireddy/tap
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

## Publish a preview

The public archive includes the signing certificate and may reveal the developer’s email and local build paths. Review the signing identity before publishing.

On the signing Mac, bump the version in DonoWall’s `mac/Info.plist`, commit it and push the matching tag (for example `v0.1.1`). From this tap checkout, run `./release.sh 0.1.1` for a local check. It clones the tag, runs the Rust, avatar and app tests, builds with Apple Development signing and verifies the archived app. Temporary files are removed on exit.

Run `./release.sh 0.1.1 --publish` to repeat the checks, create the public GitHub release and push the updated cask. Publishing requires a clean main branch, SSH access and an authenticated GitHub CLI. If the release succeeds and the tap push fails, finish the tap commit or push using the published checksum. Never replace an existing version’s archive.

Gatekeeper rejected the development-signed 0.1.0 preview during testing. Distribution beyond development requires a Developer ID signing and notarization workflow.

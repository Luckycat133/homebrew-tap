# Luckycat133 Homebrew Tap

Official Homebrew Cask tap for **[Gemini Web Studio](https://github.com/Luckycat133/gemini-web-app)** (macOS 14+ Apple Silicon).

## Install

```bash
brew tap luckycat133/tap
brew install --cask gemini-web-studio
```

Or in a single command:

```bash
brew install --cask luckycat133/tap/gemini-web-studio
```

## Upgrade

```bash
brew upgrade --cask gemini-web-studio
```

> **Note:** Gemini Web Studio is locally signed without Apple notarization. If macOS Gatekeeper warns on first launch, run:
> ```bash
> xattr -dr com.apple.quarantine "/Applications/Gemini Web Studio.app"
> ```

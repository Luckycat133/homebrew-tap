# Luckycat133 Homebrew Tap

Official Homebrew Tap for **Luckycat133** tools:
- **[agent-skills-setup](https://github.com/Luckycat133/skills-repo)** (CLI Formula): Read-only security doctor (SARIF 2.1.0), diff & zero-leak migration for 90+ AI coding IDEs/CLIs.
- **[Gemini Web Studio](https://github.com/Luckycat133/gemini-web-app)** (macOS 14+ Apple Silicon Cask).

## Install

### `agent-skills-setup` (CLI Formula)

```bash
brew install luckycat133/tap/agent-skills-setup
agent-skills-setup doctor --workspace . --scope project --format pretty
```

### `Gemini Web Studio` (macOS Cask)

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
brew upgrade luckycat133/tap/agent-skills-setup
brew upgrade --cask gemini-web-studio
```

> **Note:** Gemini Web Studio is locally signed without Apple notarization. If macOS Gatekeeper warns on first launch, run:
> ```bash
> xattr -dr com.apple.quarantine "/Applications/Gemini Web Studio.app"
> ```

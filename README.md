# Luckycat133 Homebrew Tap

Official Homebrew tap for **[Gemini Web Studio](https://github.com/Luckycat1https://github.com/Luckycat133/gemini-web-app)** (macOS 14+ Apple Silicon Cask), **[crouter](https://github.com/Luckycat133/crouter)** (multi-provider Claude Code router Formula), and **[agent-skills-setup](https://github.com/Luckycat133/skills-repohttps://github.com/Luckycat133/skills-repo)** (CLI Formula).

## Packages

| Type | Name | Version | Description |
|------|------|---------|-------------|
| Cask | `gemini-web-studio` | `0.4.6` | Native macOS control hub for Gemini Web Gateway, MCP Server, and Auto-Approver |
| Formula | `crouter` | `0.7.3` | Multi-provider Claude Code router with unified gateway and live model picker |
| Formula | `agent-skills-setup` | `0.17.0` | Read-only security doctor (SARIF 2.1.0), diff & zero-leak migration for 90+ AI coding IDEs/CLIs |

## Install

### `agent-skills-setup` (CLI Formula)

```bash
brew install luckycat133/tap/agent-skills-setup
agent-skills-setup doctor --workspace . --scope project --format pretty
```

### `Gemini Web Studio` (macOS Cask)

```bash
brew tap luckycat133/tap

# Install Gemini Web Studio (macOS 14+ Apple Silicon)
brew install --cask gemini-web-studio

# Install crouter CLI
brew install crouter
```

Or in a single command without tapping separately:

```bash
brew install --cask luckycat133/tap/gemini-web-studio
brew install luckycat133/tap/crouter
```

## Upgrade

```bash
brew upgrade luckycat133/tap/agent-skills-setup
brew upgrade --cask gemini-web-studio
brew upgrade crouter
```

> **Note:** Gemini Web Studio is locally signed without Apple notarization. If macOS Gatekeeper warns on first launch, run:
> ```bash
> xattr -dr com.apple.quarantine "/Applications/Gemini Web Studio.app"
> ```

## Verification

Validate all Formula and Cask definitions offline (Ruby syntax, pinned 64-hex SHA-256 digests, strict HTTPS URLs, version-tag consistency, and `~/Library/` containment for `zap trash` paths):

```bash
ruby scripts/audit_tap.rb
ruby test/test_tap_contract.rb
```

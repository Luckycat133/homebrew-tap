# Luckycat133 Homebrew Tap

Official Homebrew tap for **[Gemini Web Studio](https://github.com/Luckycat133/gemini-web-app)** (macOS 14+ Apple Silicon Cask) and **[crouter](https://github.com/Luckycat133/crouter)** (multi-provider Claude Code router Formula).

## Packages

| Type | Name | Version | Description |
|------|------|---------|-------------|
| Cask | `gemini-web-studio` | `0.4.4` | Native macOS control hub for Gemini Web Gateway, MCP Server, and Auto-Approver |
| Formula | `crouter` | `0.7.3` | Multi-provider Claude Code router with unified gateway and live model picker |

## Install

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

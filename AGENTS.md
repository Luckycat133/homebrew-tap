# AGENTS.md

## Repository Architecture

`luckycat133/tap` is a Homebrew tap distributing CLI formulas and a macOS cask:

- `Formula/agent-skills-setup.rb` — `agent-skills-setup` (`0.19.0`) CLI formula backed by `python@3.12`.
- `Formula/crouter.rb` — `crouter` (`0.7.3`) formula with `jq` and `node` runtime dependencies and shell completions.
- `Casks/gemini-web-studio.rb` — `gemini-web-studio` (`0.5.3`) macOS 14+ (Apple Silicon) cask.
- `lib/tap_contract.rb` — offline validation logic for Formula and Cask definitions.
- `scripts/audit_tap.rb` — CLI audit runner (`--root`, `--json`).
- `test/test_tap_contract.rb` — contract test suite.
- `.github/workflows/ci.yml` — CI workflow running offline audit and contract tests on `ubuntu-latest` and `macos-latest`.

## Security Invariants

- **Pinned 64-hex SHA-256 digests:** Every Formula and Cask must declare an explicit 64-character lowercase hexadecimal `sha256` digest matching its release artifact.
- **Strict HTTPS URLs:** All `url`, `homepage`, and `livecheck` source URLs must use `https://`.
- **Scoped `~/Library` zap paths:** Cask `zap trash` entries must stay strictly scoped under `~/Library/` application/cache/preference/saved-state paths for `com.gemini-web-mcp.studio`, avoiding broad home-directory or shared `~/.local/state` deletions.
- **No machine-specific or LAN leaks:** Repository files must contain zero `/Users/jack` paths or `.lan` hostnames.

## Verification Commands

```bash
ruby scripts/audit_tap.rb
ruby test/test_tap_contract.rb
```

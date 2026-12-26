cask "gemini-web-studio" do
  version "0.5.0"
  sha256 "2127b0abf0dee58846d3de59c5be854cda3939aa0823ff83cf9794997b942145"

  url "https://github.com/Luckycat133/gemini-web-app/releases/download/v#{version}/GeminiWebStudio-v#{version}-macos-universal.dmg"
  name "Gemini Web Studio"
  desc "Native macOS control hub for Gemini Web Gateway, MCP Server, and Auto-Approver"
  homepage "https://github.com/Luckycat133/gemini-web-app"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Gemini Web Studio.app"

  zap trash: [
    "~/Library/Application Support/com.gemini-web-mcp.studio",
    "~/Library/Caches/com.gemini-web-mcp.studio",
    "~/Library/Preferences/com.gemini-web-mcp.studio.plist",
    "~/Library/Saved Application State/com.gemini-web-mcp.studio.savedState",
  ]

  caveats <<~EOS
    Gemini Web Studio is locally signed without Apple notarization.
    If macOS Gatekeeper warns on first launch, run:
      xattr -dr com.apple.quarantine "/Applications/Gemini Web Studio.app"

    Shared runtime state and LaunchAgent receipts under ~/.local/state/gemini-web-mcp
    are preserved across upgrades and cask uninstalls so CLI/MCP sessions stay intact.
  EOS
end

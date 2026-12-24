cask "gemini-web-studio" do
  version "0.4.4"
  sha256 "9f85b0bb67c4f34ed42b81f9dd81f178c47ee114acec79ad491cd549a9cc7ac6"

  url "https://github.com/Luckycat133/gemini-web-app/releases/download/v#{version}/GeminiWebStudio-v#{version}-macos-arm64.dmg"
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

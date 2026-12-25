cask "gemini-web-studio" do
  version "0.4.6"
  sha256 "4d9bbf0f50531d014265c959d6bd7cc64045a3547c17074520a978540182cfe7"

  url "https://github.com/Luckycat133/gemini-web-app/releases/download/v#{version}/GeminiWebStudio-v#{version}-macos-universal.dmg"
  name "Gemini Web Studio"
  desc "Native macOS control hub for Gemini Web Gateway, MCP Server, and Auto-Approver"
  homepage "https://github.com/Luckycat133/gemini-web-app"

  livecheck do
    url :url
    strategy :github_latest
  end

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
  EOS
end

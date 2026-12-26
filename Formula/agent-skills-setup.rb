class AgentSkillsSetup < Formula
  desc "Security doctor, diff & zero-leak migration for AI coding IDEs/CLIs"
  homepage "https://github.com/Luckycat133/skills-repo"
  url "https://github.com/Luckycat133/skills-repo/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "021dfc5b05adb0335f23c62f7d3263db78f723ed5294898232ac7e8d5002400f"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "python@3.12"

  def install
    libexec.install Dir["skills/agent-skills-setup/scripts/*"]
    pkgshare.install "skills/agent-skills-setup"
    (bin/"agent-skills-setup").write <<~EOS
      #!/bin/bash
      export PYTHONUTF8=1
      export PYTHONDONTWRITEBYTECODE=1
      export PYTHONPATH="#{libexec}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{Formula["python@3.12"].opt_bin}/python3.12" -B "#{libexec}/migrate_context.py" "$@"
    EOS
  end

  test do
    out = shell_output("#{bin}/agent-skills-setup list-profiles")
    assert_match "claude-code", out
    assert_match "0.19.0", out
  end
end

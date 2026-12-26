class AgentSkillsSetup < Formula
  desc "Read-only security doctor (SARIF 2.1.0), diff & zero-leak migration for 90+ AI coding IDEs/CLIs"
  homepage "https://github.com/Luckycat133/skills-repo"
  url "https://github.com/Luckycat133/skills-repo/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "d62bdeb1497ad8f1214c441ed9729f31d507109c50310aaa1c623dff5336806d"
  license "MIT"

  depends_on "python@3.12"

  def install
    libexec.install "skills/agent-skills-setup/scripts/migrate_context.py"
    pkgshare.install "skills/agent-skills-setup"
    (bin/"agent-skills-setup").write <<~EOS
      #!/bin/bash
      export PYTHONUTF8=1
      export PYTHONDONTWRITEBYTECODE=1
      exec "#{Formula["python@3.12"].opt_bin}/python3.12" -B "#{libexec}/migrate_context.py" "$@"
    EOS
  end

  test do
    out = shell_output("#{bin}/agent-skills-setup list-profiles")
    assert_match "claude-code", out
    assert_match "0.17.0", out
  end
end

class Crouter < Formula
  desc "Multi-provider Claude Code router with unified gateway and live model picker"
  homepage "https://github.com/Luckycat133/crouter"
  url "https://github.com/Luckycat133/crouter/releases/download/v0.7.3/crouter-v0.7.3-source.tar.gz"
  sha256 "cfbebb01b4eb9493ab84b8360d6a2b09b3a3022039113793b6ac231d631f80b9"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "jq"
  depends_on "node"

  def install
    libexec.install "bin", "lib", "providers", "assets", "VERSION", "config.example.sh"
    executables = Dir[libexec/"bin/*"].select { |entry| File.file?(entry) && !File.symlink?(entry) }
    chmod 0755, executables unless executables.empty?
    bin.install_symlink libexec/"bin/crouter"
    bash_completion.install "completions/crouter.bash" => "crouter"
    zsh_completion.install "completions/crouter.zsh" => "_crouter"
  end

  test do
    ENV["HOME"] = testpath.to_s
    assert_match version.to_s, shell_output("#{bin}/crouter --version")
    assert_match "Usage:", shell_output("#{bin}/crouter --help")
    assert_path_exists bash_completion/"crouter"
    assert_path_exists zsh_completion/"_crouter"
  end
end

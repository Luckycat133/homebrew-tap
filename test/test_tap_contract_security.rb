# frozen_string_literal: true

require "fileutils"
require "json"
require "open3"
require "tmpdir"
require_relative "../lib/tap_contract"

module TapContractSecurityTests
  module_function

  def assert(condition, message)
    raise "Assertion failed: #{message}" unless condition
  end

  def write_file(base, rel, content)
    full = File.join(base, rel)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, content)
  end

  def run!(repo_root)
    test_embedded_credentials_and_dangerous_zap(repo_root)
    test_symlink_rejection(repo_root)
    test_cli_root_and_error_exit_codes(repo_root)
  end

  def test_embedded_credentials_and_dangerous_zap(repo_root)
    Dir.mktmpdir("homebrew_tap_sec_") do |tmp|
      write_file(tmp, "Formula/cred_tool.rb", <<~RUBY)
        class CredTool < Formula
          desc "Cred tool"
          homepage "https://example.com"
          url "https://user:pass@example.com/cred-1.0.0.tar..gz](https://user:pass@example.com/cred-1.0.0.tar.gz)"
          sha256 "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
          license "MIT"
          def install; end
          test do; end
        end
      RUBY
      write_file(tmp, "Casks/zap-app.rb", <<~RUBY)
        cask "zap-app" do
          version "1.0.0"
          sha256 "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
          url "https://example.com/Zap.dmg"
          name "Zap App"
          desc "Zap app"
          homepage "https://example.com"
          livecheck do; end
          app "Zap.app"
          zap trash: ["~/Library/Application Support", "~/Library/Preferences"]
        end
      RUBY
      res = TapContract.audit_repo(tmp)
      assert(!res.ok?, "expected credentials and dangerous zap to fail")
      joined = res.errors.join("\n")
      assert(joined.include?("url must use strict HTTPS"), "missing credential rejection: #{joined}")
      assert(joined.include?("unsafe zap trash path '~/Library/Application Support'"), "missing App Support guard")
      assert(joined.include?("unsafe zap trash path '~/Library/Preferences'"), "missing Preferences guard")
    end
    _ = repo_root
  end

  def test_symlink_rejection(repo_root)
    Dir.mktmpdir("homebrew_tap_sym_") do |tmp|
      real_f = File.join(tmp, "real_formula.rb")
      File.write(real_f, "class SymTool < Formula; end\n")
      FileUtils.mkdir_p(File.join(tmp, "Formula"))
      File.symlink(real_f, File.join(tmp, "Formula/sym_tool.rb"))

      real_c = File.join(tmp, "real_cask.rb")
      File.write(real_c, "cask 'sym-app' do; end\n")
      FileUtils.mkdir_p(File.join(tmp, "Casks"))
      File.symlink(real_c, File.join(tmp, "Casks/sym-app.rb"))

      res = TapContract.audit_repo(tmp)
      assert(!res.ok?, "expected symlinks to fail")
      joined = res.errors.join("\n")
      assert(joined.include?("symlinked formula definitions are forbidden"), "missing formula symlink error")
      assert(joined.include?("symlinked cask definitions are forbidden"), "missing cask symlink error")
    end
    _ = repo_root
  end

  def test_cli_root_and_error_exit_codes(repo_root)
    cli = File.join(repo_root, "scripts/audit_tap.rb")
    Dir.mktmpdir("homebrew_tap_cli_") do |tmp|
      out, err, status = Open3.capture3("ruby", cli, "--root", tmp, "--json")
      assert(!status.success?, "expected non-zero exit for empty tap")
      assert(status.exitstatus == 1, "expected exit status 1, got #{status.exitstatus}")
      payload = JSON.parse(out)
      assert(payload["ok"] == false, "expected ok=false in JSON error output")
      assert(!payload["errors"].empty?, "expected non-empty errors in JSON output: #{err}")
    end
  end
end

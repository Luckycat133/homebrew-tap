#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "json"
require "open3"
require "tmpdir"
require_relative "../lib/tap_contract"
require_relative "./test_tap_contract_security"

REPO_ROOT = File.expand_path("..", __dir__)

def assert(condition, message)
  raise "Assertion failed: #{message}" unless condition
end

def write_file(base, rel, content)
  full = File.join(base, rel)
  FileUtils.mkdir_p(File.dirname(full))
  File.write(full, content)
end

# 1. Live tap definitions pass strict contract audit and CLI JSON mode.
live_result = TapContract.audit_repo(REPO_ROOT)
assert(live_result.ok?, "live tap failed audit: #{live_result.errors.join('; ')}")
assert(live_result.checked_files >= 2, "expected at least 2 tap definitions, got #{live_result.checked_files}")

stdout, stderr, status = Open3.capture3("ruby", File.join(REPO_ROOT, "scripts/audit_tap.rb"), "--json")
assert(status.success?, "audit_tap.rb --json exited non-zero: #{stderr}")
payload = JSON.parse(stdout)
assert(payload["ok"] == true, "expected ok=true in JSON output")
assert(payload["errors"] == [], "expected empty errors array in JSON output")

# 2. Malformed checksum, insecure HTTP URL, missing test block, and unsafe zap trash fail closed.
Dir.mktmpdir("homebrew_tap_test_") do |tmp|
  write_file(
    tmp,
    "Formula/demo_tool.rb",
    <<~RUBY,
      class WrongName < Formula
        desc "Demo tool"
        homepage "http://insecure.example.com"
        url "https://github.com/example/demo/releases/download/v1.0.0/demo-v1.0.1.tar.gz"
        sha256 "not-a-sha256"
        license "MIT"

        def install
          bin.install "demo"
        end
      end
    RUBY
  )

  write_file(
    tmp,
    "Casks/bad-app.rb",
    <<~RUBY,
      cask "bad-app" do
        version "0.1.0"
        sha256 :no_check
        url "https://github.com/example/bad/releases/download/v\#{version}/Bad.dmg"
        name "Bad App"
        desc "Bad cask fixture"
        homepage "https://github.com/example/bad"

        livecheck do
          url :url
          strategy :github_latest
        end

        app "Bad.app"

        zap trash: [
          "~/Library/../Documents",
          "~/.ssh",
        ]
      end
    RUBY
  )

  bad_result = TapContract.audit_repo(tmp)
  assert(!bad_result.ok?, "expected bad fixtures to fail contract audit")
  joined = bad_result.errors.join("\n")
  assert(joined.include?("expected 'class DemoTool < Formula'"), "missing class mismatch error:\n#{joined}")
  assert(joined.include?("homepage must use strict HTTPS"), "missing HTTPS check:\n#{joined}")
  assert(joined.include?("malformed sha256 digest"), "missing sha256 format check:\n#{joined}")
  assert(joined.include?("inconsistent version tags"), "missing version tag drift check:\n#{joined}")
  assert(joined.include?("missing test do block"), "missing test block check:\n#{joined}")
  assert(joined.include?("sha256 :no_check is forbidden"), "missing :no_check guard:\n#{joined}")
  assert(joined.include?("unsafe zap trash path '~/Library/../Documents'"), "missing traversal zap guard:\n#{joined}")
  assert(joined.include?("unsafe zap trash path '~/.ssh'"), "missing prefix zap guard:\n#{joined}")
end

# 3. Stale version assertion in formula test block fails closed.
Dir.mktmpdir("homebrew_tap_stale_test_") do |tmp|
  write_file(
    tmp,
    "Formula/stale_tool.rb",
    <<~RUBY,
      class StaleTool < Formula
        desc "Stale tool"
        homepage "https://example.com/stale"
        url "https://example.com/stale/archive/refs/tags/v1.2.0.tar.gz"
        sha256 "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
        license "MIT"

        def install
          bin.install "stale"
        end

        test do
          out = shell_output("\#{bin}/stale --version")
          assert_match "1.1.0", out
        end
      end
    RUBY
  )

  stale_result = TapContract.audit_repo(tmp)
  assert(!stale_result.ok?, "expected stale test assertion to fail contract audit")
  assert(
    stale_result.errors.any? { |e| e.include?("test block version assertion (1.1.0) does not match url version (1.2.0)") },
    "missing test version drift error: #{stale_result.errors.join('; ')}"
  )
end

TapContractSecurityTests.run!(REPO_ROOT)

puts "ok    homebrew-tap offline contract suite passed"

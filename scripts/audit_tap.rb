#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"
require "optparse"
require_relative "../lib/tap_contract"

options = {
  root: File.expand_path("..", __dir__),
  json: false,
}

OptionParser.new do |opts|
  opts.banner = "Usage: ruby scripts/audit_tap.rb [--root DIR] [--json]"
  opts.on("--root DIR", "Tap root directory to validate") { |dir| options[:root] = dir }
  opts.on("--json", "Emit machine-readable JSON result") { options[:json] = true }
end.parse!(ARGV)

result = TapContract.audit_repo(options[:root])

if options[:json]
  puts JSON.pretty_generate(
    ok: result.ok?,
    checkedFiles: result.checked_files,
    errors: result.errors,
  )
else
  result.errors.each { |err| warn "error: #{err}" }
  puts "audited #{result.checked_files} tap definitions; #{result.errors.length} error(s)"
end

exit(result.ok? ? 0 : 1)

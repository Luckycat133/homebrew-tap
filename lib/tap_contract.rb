# frozen_string_literal: true

require "pathname"
require "ripper"
require "uri"

# Offline contract, syntax, checksum, URL, and zap-path safety validator for
# Homebrew Formula and Cask definitions in this tap.
module TapContract
  SHA256_HEX_RE = /\A[0-9a-f]{64}\z/.freeze
  MAX_DESC_LENGTH = 80
  SAFE_ZAP_PREFIX = "~/Library/"
  DANGEROUS_ZAP_PATHS = [
    "~/Library/Application Support",
    "~/Library/Preferences",
    "~/Library/Caches",
    "~/Library/Logs"
  ].freeze

  Result = Struct.new(:checked_files, :errors, keyword_init: true) do
    def ok?
      errors.empty?
    end
  end

  module_function

  def camelize_token(token)
    token.split(/[-_]/).map(&:capitalize).join
  end

  def valid_https_url?(raw_url)
    return false if raw_url.nil? || raw_url.empty?
    return false if raw_url.include?("..")

    sanitized = raw_url.gsub(/#\{[^}]+\}/, "0.0.0")
    uri = URI.parse(sanitized)
    return false if uri.userinfo && !uri.userinfo.empty?

    uri.is_a?(URI::HTTPS) && !uri.host.to_s.empty?
  rescue URI::InvalidURIError
    false
  end

  def safe_zap_path?(raw_path)
    return false unless raw_path.is_a?(String) && raw_path.start_with?(SAFE_ZAP_PREFIX)

    rel = raw_path.delete_prefix(SAFE_ZAP_PREFIX)
    return false if rel.empty? || rel.start_with?("/")

    segments = rel.split("/")
    return false if segments.empty? || segments.any? { |seg| seg.empty? || seg == "." || seg == ".." }

    normalized = "#{SAFE_ZAP_PREFIX}#{segments.join("/")}"
    !DANGEROUS_ZAP_PATHS.include?(normalized)
  end

  def audit_repo(root_dir)
    root = Pathname.new(root_dir).expand_path
    errors = []
    checked = 0

    formulas = Dir.glob(root.join("Formula", "*.rb").to_s).sort
    casks = Dir.glob(root.join("Casks", "*.rb").to_s).sort

    if formulas.empty? && casks.empty?
      errors << "tap contains neither Formula/*.rb nor Casks/*.rb definitions"
      return Result.new(checked_files: 0, errors: errors)
    end

    formulas.each do |file_path|
      checked += 1
      path = Pathname.new(file_path)
      if path.symlink?
        errors << "#{path.relative_path_from(root)}: symlinked formula definitions are forbidden"
        next
      end
      audit_formula(path, root, errors)
    end

    casks.each do |file_path|
      checked += 1
      path = Pathname.new(file_path)
      if path.symlink?
        errors << "#{path.relative_path_from(root)}: symlinked cask definitions are forbidden"
        next
      end
      audit_cask(path, root, errors)
    end

    Result.new(checked_files: checked, errors: errors)
  end

  def verify_ruby_syntax(path, rel, source, errors)
    if Ripper.sexp(source).nil?
      errors << "#{rel}: invalid Ruby syntax"
      return false
    end
    true
  end

  def audit_common_metadata(rel, source, errors)
    if source =~ /^\s*sha256\s+:no_check\b/
      errors << "#{rel}: sha256 :no_check is forbidden; pin an explicit 64-hex digest"
    elsif (m = source.match(/^\s*sha256\s+"([^"]*)"/))
      errors << "#{rel}: malformed sha256 digest '#{m[1]}'" unless SHA256_HEX_RE.match?(m[1])
    else
      errors << "#{rel}: missing sha256 checksum declaration"
    end

    if (m = source.match(/^\s*url\s+"([^"]+)"/))
      errors << "#{rel}: url must use strict HTTPS without '..' (#{m[1]})" unless valid_https_url?(m[1])
    else
      errors << "#{rel}: missing url declaration"
    end

    if (m = source.match(/^\s*homepage\s+"([^"]+)"/))
      errors << "#{rel}: homepage must use strict HTTPS without '..' (#{m[1]})" unless valid_https_url?(m[1])
    else
      errors << "#{rel}: missing homepage declaration"
    end

    if (m = source.match(/^\s*desc\s+"([^"]*)"/))
      desc = m[1].strip
      errors << "#{rel}: desc must not be empty" if desc.empty?
      if desc.length > MAX_DESC_LENGTH
        errors << "#{rel}: desc exceeds #{MAX_DESC_LENGTH} characters (#{desc.length})"
      end
    else
      errors << "#{rel}: missing desc declaration"
    end

    errors << "#{rel}: missing livecheck block" unless source.match?(/^\s*livecheck\s+do\b/)
  end

  def audit_formula(path, root, errors)
    rel = path.relative_path_from(root).to_s
    source = path.read(encoding: "UTF-8")
    return unless verify_ruby_syntax(path, rel, source, errors)

    expected_class = camelize_token(path.basename(".rb").to_s)
    unless source.match?(/^\s*class\s+#{Regexp.escape(expected_class)}\s*<\s*Formula\b/)
      errors << "#{rel}: expected 'class #{expected_class} < Formula'"
    end

    audit_common_metadata(rel, source, errors)
    errors << "#{rel}: missing SPDX license declaration" unless source.match?(/^\s*license\s+"[^"]+"/)
    errors << "#{rel}: missing def install block" unless source.match?(/^\s*def\s+install\b/)
    errors << "#{rel}: missing test do block" unless source.match?(/^\s*test\s+do\b/)

    url_match = source.match(/^\s*url\s+"([^"]+)"/)
    if url_match
      tags = url_match[1].scan(/v(\d+\.\d+\.\d+)/).flatten.uniq
      if tags.length > 1
        errors << "#{rel}: inconsistent version tags in formula url (#{tags.join(', ')})"
      end

      if (primary_tag = tags.first) && (test_match = source.match(/test\s+do\b(.*?)^\s*end\b/m))
        test_body = test_match[1]
        asserted_versions = test_body.scan(/assert_match\s+"(\d+\.\d+\.\d+)"/).flatten.uniq
        if asserted_versions.any? && !asserted_versions.include?(primary_tag)
          errors << "#{rel}: test block version assertion (#{asserted_versions.join(', ')}) does not match url version (#{primary_tag})"
        end
      end
    end
  end

  def audit_cask(path, root, errors)
    rel = path.relative_path_from(root).to_s
    source = path.read(encoding: "UTF-8")
    return unless verify_ruby_syntax(path, rel, source, errors)

    expected_token = path.basename(".rb").to_s
    unless source.match?(/^\s*cask\s+"#{Regexp.escape(expected_token)}"\s+do\b/)
      errors << "#{rel}: expected 'cask \"#{expected_token}\" do'"
    end

    audit_common_metadata(rel, source, errors)
    errors << "#{rel}: missing version declaration" unless source.match?(/^\s*version\s+"[^"]+"/)
    errors << "#{rel}: missing name declaration" unless source.match?(/^\s*name\s+"[^"]+"/)
    errors << "#{rel}: missing app artifact declaration" unless source.match?(/^\s*app\s+"[^"]+\.app"/)

    if (zap_block = source.match(/zap\s+trash:\s*\[(.*?)\]/m))
      paths = zap_block[1].scan(/"([^"]*)"/).flatten
      if paths.empty?
        errors << "#{rel}: zap trash list must not be empty"
      else
        paths.each do |zp|
          unless safe_zap_path?(zp)
            errors << "#{rel}: unsafe zap trash path '#{zp}' (must stay within #{SAFE_ZAP_PREFIX})"
          end
        end
      end
    else
      errors << "#{rel}: missing zap trash stanza"
    end
  end
end

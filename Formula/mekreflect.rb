class Mekreflect < Formula
  desc "Signed CLI suite for MCP runtime control and ML-DSA-87 receipt verification"
  homepage "https://mekreflect.com/agent-control/"
  url "https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip"
  version "1.0.0"
  sha256 "8081a441259786ec56eb34cc435b23b885d7152fc04c7a79272179ab87635181"
  license :cannot_represent

  depends_on :macos
  depends_on arch: :arm64

  def install
    libexec.install "cli", "share", "config", "README.txt"

    %w[mek-mcp-proxy mekshield-gatewayd mek-attest-verify].each do |tool|
      chmod 0755, libexec/"cli"/tool
      (bin/tool).write <<~SH
        #!/bin/sh
        set -eu
        exec "#{libexec}/cli/#{tool}" "$@"
      SH
      chmod 0755, bin/tool
    end
  end

  def caveats
    <<~EOS
      Apple-notarized Mach-O arm64 binaries are installed untouched under:
        #{opt_libexec}/cli

      Installed commands:
        mek-mcp-proxy         MCP schema proxy and IDE PreToolUse hook firewall
        mekshield-gatewayd    Native Rust deterministic policy gateway
        mek-attest-verify     Standalone offline FIPS-204 ML-DSA-87 receipt verifier

      Default policy and bundled time-bounded evaluation license:
        #{opt_libexec}/config/policy_default_v2.json
        #{opt_libexec}/share/eval_v1.lic

      Verify Apple Developer ID signatures offline:
        codesign --verify --strict --verbose=2 \\
          #{opt_libexec}/cli/mek-mcp-proxy \\
          #{opt_libexec}/cli/mekshield-gatewayd \\
          #{opt_libexec}/cli/mek-attest-verify
    EOS
  end

  test do
    attest_out = shell_output("#{bin}/mek-attest-verify --self-test --json")
    assert_match(/"ok":\s*true/, attest_out)
    assert_match(/"rogue_signer_rejected":\s*true/, attest_out)

    proxy_out = shell_output("#{bin}/mek-mcp-proxy --self-test --json")
    assert_match(/"ok":\s*true/, proxy_out)

    doctor_out = shell_output("#{bin}/mek-mcp-proxy doctor --json")
    assert_match(/"ok":\s*true/, doctor_out)
    assert_match(/"license_valid":\s*true/, doctor_out)

    gateway_out = shell_output("#{bin}/mekshield-gatewayd --self-test --json")
    assert_match(/"ok":\s*true/, gateway_out)
  end
end

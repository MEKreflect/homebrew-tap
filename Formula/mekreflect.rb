class Mekreflect < Formula
  desc "Signed CLI suite for MCP runtime control and ML-DSA-87 receipt verification"
  homepage "https://mekreflect.com/agent-control/"
  url "https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip"
  version "1.0.0"
  sha256 "8081a441259786ec56eb34cc435b23b885d7152fc04c7a79272179ab87635181"
  license :cannot_represent

  depends_on macos: :sonoma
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
      Apple-notarized macOS arm64 binaries are installed under:
        #{opt_libexec}/cli

      Installed commands:
        mek-mcp-proxy         MCP schema proxy and IDE PreToolUse hook firewall
        mekshield-gatewayd    Deterministic Rust policy gateway
        mek-attest-verify     Standalone offline ML-DSA-87 receipt verifier (no license key required)

      Default policy and bundled local evaluation license (valid through 2027-02-07 UTC):
        #{opt_libexec}/config/policy_default_v2.json
        #{opt_libexec}/share/eval_v1.lic

      Verify Apple Developer ID signatures and TeamIdentifier=UQBGWBWKAD offline:
        codesign --verify --strict --verbose=2 \\
          -R '=anchor apple generic and certificate leaf[subject.OU] = "UQBGWBWKAD"' \\
          #{opt_libexec}/cli/mek-mcp-proxy \\
          #{opt_libexec}/cli/mekshield-gatewayd \\
          #{opt_libexec}/cli/mek-attest-verify

      Entity alignment (MEKREFLEKT KONSULTANTS D.O.O.E.L. / MEKREFLECT CONSULTANTS DOOEL Skopje)
      and out-of-band SHA-256 digests:
        https://mekreflect.com/legal/#entity-alignment
        https://mekreflect.com/developers/SHA256SUMS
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

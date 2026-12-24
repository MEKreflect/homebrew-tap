cask "mekproof" do
  version "1.0.0"
  sha256 "7c2265115049512c83a7158cf1361c27a9eedae539dfa6eec8d4a0050148438f"

  url "https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v#{version}/MEKProof-darwin-arm64.dmg",
      verified: "github.com/MEKreflect/MEKreflect-Releases/"
  name "MEKProof"
  desc "Apple-notarized offline post-quantum signing and receipt verification studio"
  homepage "https://mekreflect.com/mekproof/"

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "MEKProof.app"

  zap trash: [
    "~/Library/Application Support/com.mekreflect.proofstudio",
    "~/Library/Caches/com.mekreflect.proofstudio",
    "~/Library/Preferences/com.mekreflect.proofstudio.plist",
    "~/Library/Saved Application State/com.mekreflect.proofstudio.savedState",
  ]

  caveats <<~EOS
    MEKProof.app is signed and Apple-notarized by:
      MEKREFLEKT KONSULTANTS D.O.O.E.L. (Team ID: UQBGWBWKAD)

    Verify Apple Developer ID signature, Gatekeeper acceptance, and stapled notarization offline:
      codesign --verify --deep --strict --verbose=2 \\
        -R '=anchor apple generic and certificate leaf[subject.OU] = "UQBGWBWKAD"' \\
        /Applications/MEKProof.app
      spctl -a -vvv -t exec /Applications/MEKProof.app
      xcrun stapler validate /Applications/MEKProof.app

    Entity alignment (MEKREFLEKT KONSULTANTS D.O.O.E.L. / MEKREFLECT CONSULTANTS DOOEL Skopje)
    and out-of-band SHA-256 digests:
      https://mekreflect.com/legal/#entity-alignment
      https://mekreflect.com/developers/SHA256SUMS
  EOS
end

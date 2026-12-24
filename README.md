# MEKreflect Homebrew Tap

Official Homebrew tap for Apple-notarized public macOS Apple Silicon (`arm64`) releases from **MEKreflect**.

All distributed macOS binaries and disk images are fetched directly from immutable GitHub Release artifacts in [`MEKreflect/MEKreflect-Releases`](https://github.com/MEKreflect/MEKreflect-Releases/releases/tag/v1.0.0) and are Apple Developer ID signed and notarized for macOS 14 Sonoma or newer on Apple Silicon.

## Quickstart

Install the signed CLI suite (`mek-mcp-proxy`, `mekshield-gatewayd`, `mek-attest-verify`) and run all four JSON self-tests in one step:

```sh
brew install MEKreflect/tap/mekreflect && brew test mekreflect
```

Install the Apple-notarized MEKProof desktop verification studio (`MEKProof.app`):

```sh
brew install --cask MEKreflect/tap/mekproof
```

Or add the tap once and install packages by short name:

```sh
brew tap MEKreflect/tap
brew install mekreflect
brew install --cask mekproof
```

## Public Release `v1.0.0` Artifacts (`darwin-arm64`)

| Package | Upstream Asset | SHA-256 |
| :-- | :-- | :-- |
| `Formula/mekreflect.rb` | [`mek-cli-darwin-arm64.zip`](https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip) | `8081a441259786ec56eb34cc435b23b885d7152fc04c7a79272179ab87635181` |
| `Casks/mekproof.rb` | [`MEKProof-darwin-arm64.dmg`](https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/MEKProof-darwin-arm64.dmg) | `7c2265115049512c83a7158cf1361c27a9eedae539dfa6eec8d4a0050148438f` |

## CLI Self-Tests After Install

```sh
mek-attest-verify --self-test --json
mek-mcp-proxy doctor --json
mek-mcp-proxy --self-test --json
mekshield-gatewayd --self-test --json
```

`mek-attest-verify` runs standalone with no license key required. `mek-mcp-proxy` and `mekshield-gatewayd` automatically load the bundled time-bounded local ML-DSA-87 evaluation license (`share/eval_v1.lic`, valid through `2027-02-07 UTC`) and default policy (`config/policy_default_v2.json`) inside the formula `libexec` directory. For commercial deployment licensing, see [mekreflect.com/pricing/](https://mekreflect.com/pricing/).

## Offline Verification

### 1. Verify Tap Manifest SHA-256 Checksums

Inside a local clone of this tap repository:

```sh
shasum -a 256 -c SHA256SUMS.txt
```

### 2. Verify Upstream Release Archive SHA-256 Checksums and Out-of-Band Digests

Download `SHA256SUMS.txt` alongside the `v1.0.0` release assets from `MEKreflect/MEKreflect-Releases`, verify locally, and cross-check digests out of band against `mekreflect.com`:

```sh
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/SHA256SUMS.txt
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/MEKProof-darwin-arm64.dmg
shasum -a 256 -c SHA256SUMS.txt
curl -fsSL https://mekreflect.com/developers/SHA256SUMS | grep -E "mek-cli-darwin-arm64\.zip|MEKProof-darwin-arm64\.dmg"
```

### 3. Verify Code Signatures and Team Identifier on Installed CLI Binaries

Enforce cryptographic Team Identifier pinning (`TeamIdentifier=UQBGWBWKAD`) across all three installed binaries:

```sh
MEK_LIBEXEC="$(brew --prefix mekreflect)/libexec"
codesign --verify --strict --verbose=2 \
  -R '=anchor apple generic and certificate leaf[subject.OU] = "UQBGWBWKAD"' \
  "${MEK_LIBEXEC}/cli/mek-mcp-proxy" \
  "${MEK_LIBEXEC}/cli/mekshield-gatewayd" \
  "${MEK_LIBEXEC}/cli/mek-attest-verify"

for bin in mek-mcp-proxy mekshield-gatewayd mek-attest-verify; do
  echo "=== ${bin} ==="
  codesign -dv --verbose=4 "${MEK_LIBEXEC}/cli/${bin}" 2>&1 | grep -E "Authority=|TeamIdentifier="
done
```

Expected signing output for each binary:

```text
Authority=Developer ID Application: MEKREFLEKT KONSULTANTS D.O.O.E.L. (UQBGWBWKAD)
Authority=Developer ID Certification Authority
Authority=Apple Root CA
TeamIdentifier=UQBGWBWKAD
```

### 4. Verify Apple Notarization and Gatekeeper Acceptance (`MEKProof.app`)

```sh
codesign --verify --deep --strict --verbose=2 \
  -R '=anchor apple generic and certificate leaf[subject.OU] = "UQBGWBWKAD"' \
  /Applications/MEKProof.app
spctl -a -vvv -t exec /Applications/MEKProof.app
xcrun stapler validate /Applications/MEKProof.app
```

Expected Gatekeeper output includes:

```text
/Applications/MEKProof.app: accepted
source=Notarized Developer ID
origin=Developer ID Application: MEKREFLEKT KONSULTANTS D.O.O.E.L. (UQBGWBWKAD)
```

## Signing Identity and License

- **Corporate Entity:** `MEKREFLECT CONSULTANTS DOOEL Skopje`
- **Apple Developer Organization:** `MEKREFLEKT KONSULTANTS D.O.O.E.L.`
- **Apple Team Identifier:** `UQBGWBWKAD`
- **Entity Alignment:** `MEKREFLEKT KONSULTANTS D.O.O.E.L.` is the Macedonian-registry phonetic transliteration (`K` vs `C`) on the Apple Developer ID certificate for `MEKREFLECT CONSULTANTS DOOEL Skopje`. See [mekreflect.com/legal/#entity-alignment](https://mekreflect.com/legal/#entity-alignment).
- **Out-of-Band Digests:** [mekreflect.com/developers/SHA256SUMS](https://mekreflect.com/developers/SHA256SUMS)
- **Tap Formula and Cask Definitions License:** Apache License 2.0 (see [LICENSE](LICENSE) and [NOTICE](NOTICE)). Distributed macOS binaries are governed by their applicable evaluation and commercial terms at [mekreflect.com/terms/](https://mekreflect.com/terms/).
- **Website:** [mekreflect.com](https://mekreflect.com/)

# MEKreflect Homebrew Tap

Official Homebrew tap for Apple-notarized public macOS Apple Silicon (`arm64`) releases from **MEKreflect** (**MEKREFLECT CONSULTANTS DOOEL Skopje**).

All distributed macOS binaries and disk images are fetched directly from immutable GitHub Release artifacts in [`MEKreflect/MEKreflect-Releases`](https://github.com/MEKreflect/MEKreflect-Releases/releases/tag/v1.0.0), signed and notarized under Apple Developer ID organization **MEKREFLEKT KONSULTANTS D.O.O.E.L.** (`TeamIdentifier=UQBGWBWKAD`).

## Installation

Add the tap:

```sh
brew tap MEKreflect/tap
```

Install the signed CLI suite (`mek-mcp-proxy`, `mekshield-gatewayd`, `mek-attest-verify`):

```sh
brew install mekreflect
```

Install the Apple-notarized MEKProof desktop verification studio (`MEKProof.app`, macOS 14 Sonoma or newer on Apple Silicon):

```sh
brew install --cask mekproof
```

## Public Release `v1.0.0` Artifacts (`darwin-arm64`)

| Package | Upstream Asset | SHA-256 |
| --- | --- | --- |
| `Formula/mekreflect.rb` | [`mek-cli-darwin-arm64.zip`](https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip) | `8081a441259786ec56eb34cc435b23b885d7152fc04c7a79272179ab87635181` |
| `Casks/mekproof.rb` | [`MEKProof-darwin-arm64.dmg`](https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/MEKProof-darwin-arm64.dmg) | `7c2265115049512c83a7158cf1361c27a9eedae539dfa6eec8d4a0050148438f` |

## CLI Self-Tests After Install

```sh
mek-attest-verify --self-test --json
mek-mcp-proxy doctor --json
mek-mcp-proxy --self-test --json
mekshield-gatewayd --self-test --json
```

`mek-attest-verify` runs standalone with no license file. `mek-mcp-proxy` and `mekshield-gatewayd` automatically load the bundled time-bounded local ML-DSA-87 evaluation license (`share/eval_v1.lic`) and hardened default policy (`config/policy_default_v2.json`) inside the formula `libexec` directory. For commercial deployment licensing, see [https://mekreflect.com/pricing/](https://mekreflect.com/pricing/).

## Offline Verification

### 1. Verify Tap Manifest SHA-256 Checksums

Inside a local clone of this tap repository:

```sh
shasum -a 256 -c SHA256SUMS.txt
```

### 2. Verify Upstream Release Archive SHA-256 Checksums

Download `SHA256SUMS.txt` alongside the `v1.0.0` release assets from `MEKreflect/MEKreflect-Releases` and verify:

```sh
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/SHA256SUMS.txt
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/mek-cli-darwin-arm64.zip
curl -fsSLO https://github.com/MEKreflect/MEKreflect-Releases/releases/download/v1.0.0/MEKProof-darwin-arm64.dmg
shasum -a 256 -c SHA256SUMS.txt
```

### 3. Verify Apple Notarization and Gatekeeper Acceptance (`MEKProof.app`)

```sh
spctl -a -vvv -t exec /Applications/MEKProof.app
xcrun stapler validate /Applications/MEKProof.app
```

Expected Gatekeeper output includes:

```text
/Applications/MEKProof.app: accepted
source=Notarized Developer ID
origin=Developer ID Application: MEKREFLEKT KONSULTANTS D.O.O.E.L. (UQBGWBWKAD)
```

### 4. Verify Code Signatures on Installed CLI Binaries

```sh
MEK_LIBEXEC="$(brew --prefix mekreflect)/libexec"
codesign --verify --strict --verbose=2 \
  "${MEK_LIBEXEC}/cli/mek-mcp-proxy" \
  "${MEK_LIBEXEC}/cli/mekshield-gatewayd" \
  "${MEK_LIBEXEC}/cli/mek-attest-verify"
codesign -dv --verbose=4 "${MEK_LIBEXEC}/cli/mek-mcp-proxy" 2>&1 | grep -E "Authority=|TeamIdentifier="
```

## Signing Identity and License

- **Corporate Entity:** `MEKREFLECT CONSULTANTS DOOEL Skopje`
- **Apple Developer Organization:** `MEKREFLEKT KONSULTANTS D.O.O.E.L.`
- **Apple Team Identifier:** `UQBGWBWKAD`
- **Tap Formula and Cask Definitions License:** Apache License 2.0 (see [LICENSE](LICENSE))
- **Website:** [https://mekreflect.com](https://mekreflect.com)

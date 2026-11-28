# Homebrew formula template for OverSky daemon.
#
# This file is a TEMPLATE. The release workflow (.github/workflows/
# daemon-release.yml, bump-formula job) renders it with the tag's version
# + each asset's sha256 and commits the result to the tap repo at
#   github.com/dush1023/homebrew-oversky:Formula/oversky.rb
#
# The rendered per-arch url/sha256 values point at the PUBLIC CloudFront feed,
# NOT at github.com — the GitHub repo is private, so its Release assets 404 for public
# users. The bump-formula job sets BASE to
#   https://updates.skrr.ai/daemon/releases/<version>
# and each URL resolves to <BASE>/oversky-<platform>-<arch>. Keep that BASE in
# lockstep with scripts/install-daemon.sh's download base. The oversky-* objects
# are the compat stem — the signed manifest names the skrrd-* copies of the same
# bytes, and this formula's checksums come from those entries.
#
# Placeholders (all single-quoted so shell interpolation can't clash):
#   0.8.208                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.208/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   ca9de18edd8ffb80704cb3ae54d402c8ca9455914ec1bab0b320c1e5e04d0e90       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.208/oversky-darwin-x64, 386bafbb70acc2f56c33f66dc53db04892b8bc6891dfa748a79ea782ddcbdf2a
#   https://updates.skrr.ai/daemon/releases/0.8.208/oversky-linux-x64,  91b979d68db8b4569962e6e0db5cfaa18aa38e90bb992250273a9d2ec0328f78
#   https://updates.skrr.ai/daemon/releases/0.8.208/oversky-linux-arm64, 69b21ec4e663680d042066de84aa45dfbb3f5b250c998a55a58652f80282c079
#
# Install path for users (once the tap exists):
#   brew tap dush1023/oversky
#   brew install oversky
#   oversky setup
#
# Upgrade path:
#   brew upgrade oversky
#
# The `oversky setup` command combines login + OS service install into one
# step (see daemon/src/index.ts). Users should never have to edit config
# files manually.

class Oversky < Formula
  desc "Local AI agent executor for OverSky"
  homepage "https://github.com/skrr-ai/OverSky"
  license "UNLICENSED"
  version "0.8.208"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.208/oversky-darwin-arm64"
      sha256 "ca9de18edd8ffb80704cb3ae54d402c8ca9455914ec1bab0b320c1e5e04d0e90"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.208/oversky-darwin-x64"
      sha256 "386bafbb70acc2f56c33f66dc53db04892b8bc6891dfa748a79ea782ddcbdf2a"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.208/oversky-linux-arm64"
      sha256 "69b21ec4e663680d042066de84aa45dfbb3f5b250c998a55a58652f80282c079"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.208/oversky-linux-x64"
      sha256 "91b979d68db8b4569962e6e0db5cfaa18aa38e90bb992250273a9d2ec0328f78"
    end
  end

  def install
    # Bun-compiled binaries ship as a single file named by platform + arch.
    # Normalize to "oversky" at install time so the tap's entry point is
    # stable regardless of the user's platform.
    binaries = Dir["oversky-*"]
    odie "no oversky-* binary in release asset" if binaries.empty?
    odie "multiple oversky-* binaries in release asset: #{binaries}" if binaries.size > 1
    bin.install binaries.first => "oversky"
  end

  test do
    # Smoke test — verifies the binary loads and the embedded version
    # matches the formula version. If this ever drifts, the release
    # workflow is broken.
    assert_match version.to_s, shell_output("#{bin}/oversky --version")
  end
end

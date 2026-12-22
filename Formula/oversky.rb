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
#   0.8.273                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.273/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   6c7979504a62f67dfa1c1394f9e1693f601d2375d1934b5065ba3be6ec94fd1a       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.273/oversky-darwin-x64, 2b271247d32eeea0f756039198596ea9220aa27c54a32a3e357cfe2370c97cf1
#   https://updates.skrr.ai/daemon/releases/0.8.273/oversky-linux-x64,  ad022ec8ec0b17b2d876c3d3c82119b8b365b44885324bf9be56e30544eac988
#   https://updates.skrr.ai/daemon/releases/0.8.273/oversky-linux-arm64, e7e1667ed93fe37985f5c4bb048c564a941e7b25e124789455ca3783fd32afb3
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
  version "0.8.273"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.273/oversky-darwin-arm64"
      sha256 "6c7979504a62f67dfa1c1394f9e1693f601d2375d1934b5065ba3be6ec94fd1a"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.273/oversky-darwin-x64"
      sha256 "2b271247d32eeea0f756039198596ea9220aa27c54a32a3e357cfe2370c97cf1"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.273/oversky-linux-arm64"
      sha256 "e7e1667ed93fe37985f5c4bb048c564a941e7b25e124789455ca3783fd32afb3"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.273/oversky-linux-x64"
      sha256 "ad022ec8ec0b17b2d876c3d3c82119b8b365b44885324bf9be56e30544eac988"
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

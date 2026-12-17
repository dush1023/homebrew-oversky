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
#   0.8.255                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.255/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   88d0cd9ee0d1c5fb9803e27522e6fd6102866229be85ed3d1f13b3d5667ac8ac       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.255/oversky-darwin-x64, 07fea9473e21e846e1684ef183265153db816a3600ad9260e7f87ba8f331abd9
#   https://updates.skrr.ai/daemon/releases/0.8.255/oversky-linux-x64,  3a0895680b0d44748564f01e29e69d75df10e2a9d1b9c862c980b9174a8526d0
#   https://updates.skrr.ai/daemon/releases/0.8.255/oversky-linux-arm64, d0f1b7a93db168c7a2127de775c86f136050cf07b70e2ff0fbbd6c900ff09044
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
  version "0.8.255"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/oversky-darwin-arm64"
      sha256 "88d0cd9ee0d1c5fb9803e27522e6fd6102866229be85ed3d1f13b3d5667ac8ac"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/oversky-darwin-x64"
      sha256 "07fea9473e21e846e1684ef183265153db816a3600ad9260e7f87ba8f331abd9"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/oversky-linux-arm64"
      sha256 "d0f1b7a93db168c7a2127de775c86f136050cf07b70e2ff0fbbd6c900ff09044"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/oversky-linux-x64"
      sha256 "3a0895680b0d44748564f01e29e69d75df10e2a9d1b9c862c980b9174a8526d0"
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

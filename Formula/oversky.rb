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
#   0.8.231                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.231/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   3f54ad55c07a2048662af4b93bb6b3989a413a036b5897e316d10919f2573d8d       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.231/oversky-darwin-x64, 03f47dd714b6ba62d2f5cdfa2e266c7aa9b92b70bc8c1aafedb90a6697c992a0
#   https://updates.skrr.ai/daemon/releases/0.8.231/oversky-linux-x64,  bfed12edade5fe397bb60680dd85b7fa75ac2e3994c7704b7e9af410119632c8
#   https://updates.skrr.ai/daemon/releases/0.8.231/oversky-linux-arm64, 894fc5cb4df7cd5366c5e2861d693e2fd8b38bd3d59d988ac9cbcd07d29806c0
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
  version "0.8.231"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.231/oversky-darwin-arm64"
      sha256 "3f54ad55c07a2048662af4b93bb6b3989a413a036b5897e316d10919f2573d8d"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.231/oversky-darwin-x64"
      sha256 "03f47dd714b6ba62d2f5cdfa2e266c7aa9b92b70bc8c1aafedb90a6697c992a0"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.231/oversky-linux-arm64"
      sha256 "894fc5cb4df7cd5366c5e2861d693e2fd8b38bd3d59d988ac9cbcd07d29806c0"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.231/oversky-linux-x64"
      sha256 "bfed12edade5fe397bb60680dd85b7fa75ac2e3994c7704b7e9af410119632c8"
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

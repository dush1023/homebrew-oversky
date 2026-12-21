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
#   0.8.265                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.265/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   6765dae0603965a089e431b42d9679f53e3cf7e0ae5f52778651ec2dee453f9c       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.265/oversky-darwin-x64, 3214789a5c0f0c95c4f0079c3d1c8c9a9cd55c8f06dd24f8901c96197c27450a
#   https://updates.skrr.ai/daemon/releases/0.8.265/oversky-linux-x64,  4cca73cc8a4ed79ac9d08076d84c35c9011e36df6b73b723072b6cfad39d2969
#   https://updates.skrr.ai/daemon/releases/0.8.265/oversky-linux-arm64, f73e3df864c1ac8e02c2729b23ed33aad09505bbaea7b4a4fbd1b96d4cd970c5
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
  version "0.8.265"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.265/oversky-darwin-arm64"
      sha256 "6765dae0603965a089e431b42d9679f53e3cf7e0ae5f52778651ec2dee453f9c"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.265/oversky-darwin-x64"
      sha256 "3214789a5c0f0c95c4f0079c3d1c8c9a9cd55c8f06dd24f8901c96197c27450a"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.265/oversky-linux-arm64"
      sha256 "f73e3df864c1ac8e02c2729b23ed33aad09505bbaea7b4a4fbd1b96d4cd970c5"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.265/oversky-linux-x64"
      sha256 "4cca73cc8a4ed79ac9d08076d84c35c9011e36df6b73b723072b6cfad39d2969"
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

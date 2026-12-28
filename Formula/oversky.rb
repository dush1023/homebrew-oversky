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
#   0.8.294                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.294/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   0324fcd88dc2b71d69eb35795f8f5fcbba3537647665208623d4c439dbf17ebb       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.294/oversky-darwin-x64, ac1b625c4b8740f3f23f9923c41544fad476c367cf7d474769db6039293bfb2f
#   https://updates.skrr.ai/daemon/releases/0.8.294/oversky-linux-x64,  55923b2d5406aa1277bda77290c288e0ba0119e3b3f0783571157c73fb25e3d5
#   https://updates.skrr.ai/daemon/releases/0.8.294/oversky-linux-arm64, dc155d2b6f0ec3c490eda389ac41776a48c3a311faa2e41f858b8d6b9a99e800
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
  version "0.8.294"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.294/oversky-darwin-arm64"
      sha256 "0324fcd88dc2b71d69eb35795f8f5fcbba3537647665208623d4c439dbf17ebb"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.294/oversky-darwin-x64"
      sha256 "ac1b625c4b8740f3f23f9923c41544fad476c367cf7d474769db6039293bfb2f"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.294/oversky-linux-arm64"
      sha256 "dc155d2b6f0ec3c490eda389ac41776a48c3a311faa2e41f858b8d6b9a99e800"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.294/oversky-linux-x64"
      sha256 "55923b2d5406aa1277bda77290c288e0ba0119e3b3f0783571157c73fb25e3d5"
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

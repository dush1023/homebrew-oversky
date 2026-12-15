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
#   0.8.242                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.242/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   d8a2ae97f9d9920cae7e1b2a6dac5beb86fac5325c8a24f9f00048a64040fe3b       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.242/oversky-darwin-x64, 6378d6bf99b5b86e4aa9fdf03ea9ffbd29552f8a02d2462e76dd810e3fc32f69
#   https://updates.skrr.ai/daemon/releases/0.8.242/oversky-linux-x64,  bb245bffcec6ea6587e30fad2ff2330033aae92ca914188124c63631e71726ef
#   https://updates.skrr.ai/daemon/releases/0.8.242/oversky-linux-arm64, 1f40b0c104d5ee4c8bac4fc376dad4dc084cb901660d8eb0b25322e9e4b6284b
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
  version "0.8.242"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.242/oversky-darwin-arm64"
      sha256 "d8a2ae97f9d9920cae7e1b2a6dac5beb86fac5325c8a24f9f00048a64040fe3b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.242/oversky-darwin-x64"
      sha256 "6378d6bf99b5b86e4aa9fdf03ea9ffbd29552f8a02d2462e76dd810e3fc32f69"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.242/oversky-linux-arm64"
      sha256 "1f40b0c104d5ee4c8bac4fc376dad4dc084cb901660d8eb0b25322e9e4b6284b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.242/oversky-linux-x64"
      sha256 "bb245bffcec6ea6587e30fad2ff2330033aae92ca914188124c63631e71726ef"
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

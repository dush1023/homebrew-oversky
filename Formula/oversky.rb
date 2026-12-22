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
#   0.8.274                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.274/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   9b992853d0213e1173118968fa45919be433c0dc632f3c27b6e47fa69a067082       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.274/oversky-darwin-x64, 6b2e04a9243cee1af244f6ca12fde989f1e5852f7b07885c8ac7937c26e241d6
#   https://updates.skrr.ai/daemon/releases/0.8.274/oversky-linux-x64,  a5bedd5f68584695dc7acd794adab4f7a65df3a063b608e90693ce2033489142
#   https://updates.skrr.ai/daemon/releases/0.8.274/oversky-linux-arm64, 4a9b10f8ccda9872010cdad35e9b3b1036f0ddf69f98bd96058f436509025c3f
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
  version "0.8.274"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.274/oversky-darwin-arm64"
      sha256 "9b992853d0213e1173118968fa45919be433c0dc632f3c27b6e47fa69a067082"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.274/oversky-darwin-x64"
      sha256 "6b2e04a9243cee1af244f6ca12fde989f1e5852f7b07885c8ac7937c26e241d6"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.274/oversky-linux-arm64"
      sha256 "4a9b10f8ccda9872010cdad35e9b3b1036f0ddf69f98bd96058f436509025c3f"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.274/oversky-linux-x64"
      sha256 "a5bedd5f68584695dc7acd794adab4f7a65df3a063b608e90693ce2033489142"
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

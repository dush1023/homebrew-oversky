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
#   0.8.221                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.221/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   20459debe336dab960ce99562847c1b1770498f586bd82f704b053b42921fe8f       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.221/oversky-darwin-x64, 7cda40b8693f80458dff5757c72c1b6a33b92d3b76fdb1e45e95fa820b530502
#   https://updates.skrr.ai/daemon/releases/0.8.221/oversky-linux-x64,  93dfbcf6d04001bebda030ab546eaee5650e8ec545fedd1e7c82468827fa384c
#   https://updates.skrr.ai/daemon/releases/0.8.221/oversky-linux-arm64, 6d810119b0bb118961e9534b95a68299d0b841ea77b2f3c52c59e73cf4bd7a81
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
  version "0.8.221"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.221/oversky-darwin-arm64"
      sha256 "20459debe336dab960ce99562847c1b1770498f586bd82f704b053b42921fe8f"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.221/oversky-darwin-x64"
      sha256 "7cda40b8693f80458dff5757c72c1b6a33b92d3b76fdb1e45e95fa820b530502"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.221/oversky-linux-arm64"
      sha256 "6d810119b0bb118961e9534b95a68299d0b841ea77b2f3c52c59e73cf4bd7a81"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.221/oversky-linux-x64"
      sha256 "93dfbcf6d04001bebda030ab546eaee5650e8ec545fedd1e7c82468827fa384c"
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

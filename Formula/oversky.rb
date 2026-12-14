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
#   0.8.239                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.239/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   30554da4d86ea6b1e26cdcc473529c05619a7c092b4ecc35f9c2c413f3a99032       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.239/oversky-darwin-x64, d43a53ad439b6041f48134c13920a8ae9b20d716a5788b7be0201668622f1b70
#   https://updates.skrr.ai/daemon/releases/0.8.239/oversky-linux-x64,  a4c8a7f21048fa9d1eae5259bd6077c7ec893caeda832318be951f944d2f90f6
#   https://updates.skrr.ai/daemon/releases/0.8.239/oversky-linux-arm64, 2ed412bfa0a06ab50c1f13421a7255ab5bc784b2fbc216b8579f07c56a4ce16b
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
  version "0.8.239"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.239/oversky-darwin-arm64"
      sha256 "30554da4d86ea6b1e26cdcc473529c05619a7c092b4ecc35f9c2c413f3a99032"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.239/oversky-darwin-x64"
      sha256 "d43a53ad439b6041f48134c13920a8ae9b20d716a5788b7be0201668622f1b70"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.239/oversky-linux-arm64"
      sha256 "2ed412bfa0a06ab50c1f13421a7255ab5bc784b2fbc216b8579f07c56a4ce16b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.239/oversky-linux-x64"
      sha256 "a4c8a7f21048fa9d1eae5259bd6077c7ec893caeda832318be951f944d2f90f6"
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

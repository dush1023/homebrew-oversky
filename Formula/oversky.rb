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
#   0.8.270                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.270/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   a9798efd083d237adeee6f219b84f412c90c6b9c0f4f3cfd8c11a89309e709ff       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.270/oversky-darwin-x64, f660586bbcb05a4d04fe161e7b338ff60f4ecf6b6116714c83877bdf7b1d2df3
#   https://updates.skrr.ai/daemon/releases/0.8.270/oversky-linux-x64,  dd827a3791871e2171331fc06d8b8b3964ef96cf3e23ee70a576804651dfad6a
#   https://updates.skrr.ai/daemon/releases/0.8.270/oversky-linux-arm64, 8662154e91e16144167cce7b0fab46e4f63676bba59ef564f08823a0e1d69316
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
  version "0.8.270"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.270/oversky-darwin-arm64"
      sha256 "a9798efd083d237adeee6f219b84f412c90c6b9c0f4f3cfd8c11a89309e709ff"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.270/oversky-darwin-x64"
      sha256 "f660586bbcb05a4d04fe161e7b338ff60f4ecf6b6116714c83877bdf7b1d2df3"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.270/oversky-linux-arm64"
      sha256 "8662154e91e16144167cce7b0fab46e4f63676bba59ef564f08823a0e1d69316"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.270/oversky-linux-x64"
      sha256 "dd827a3791871e2171331fc06d8b8b3964ef96cf3e23ee70a576804651dfad6a"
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

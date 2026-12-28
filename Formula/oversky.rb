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
#   0.8.290                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.290/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   9efda85f4cc5e0b5ec522aa064fa452c0b666f03c39b8998604bf61975cf6ed6       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.290/oversky-darwin-x64, 4df4b47b97963a63b96fdd314eb52f0637966495199b007b0ef6bcd6f7201be6
#   https://updates.skrr.ai/daemon/releases/0.8.290/oversky-linux-x64,  7257af6509a04eb4f470c2869f0d0d5e5959d707c6f186382acc4580ec5127da
#   https://updates.skrr.ai/daemon/releases/0.8.290/oversky-linux-arm64, 1ea74a963dec4a18b75b3e93fb021535f1687f8b98dd07aff107f82ce8102a4a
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
  version "0.8.290"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.290/oversky-darwin-arm64"
      sha256 "9efda85f4cc5e0b5ec522aa064fa452c0b666f03c39b8998604bf61975cf6ed6"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.290/oversky-darwin-x64"
      sha256 "4df4b47b97963a63b96fdd314eb52f0637966495199b007b0ef6bcd6f7201be6"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.290/oversky-linux-arm64"
      sha256 "1ea74a963dec4a18b75b3e93fb021535f1687f8b98dd07aff107f82ce8102a4a"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.290/oversky-linux-x64"
      sha256 "7257af6509a04eb4f470c2869f0d0d5e5959d707c6f186382acc4580ec5127da"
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

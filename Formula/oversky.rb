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
#   0.8.226                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.226/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   155356ec5cf525b1a9835241b926c583acf91989840eafb081d49e8fbb61f0d8       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.226/oversky-darwin-x64, 47b30889128786b1dbfc935b2a090a217b6eb27790c33131ff199446a9624b63
#   https://updates.skrr.ai/daemon/releases/0.8.226/oversky-linux-x64,  e3107999b7355454089c0e8684275f474d820a6e9594db22b35784cacbce5108
#   https://updates.skrr.ai/daemon/releases/0.8.226/oversky-linux-arm64, 3e3da3aebe107190b691d85cdfee368d3f4a21a03527b18308050fac4bf8b73b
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
  version "0.8.226"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.226/oversky-darwin-arm64"
      sha256 "155356ec5cf525b1a9835241b926c583acf91989840eafb081d49e8fbb61f0d8"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.226/oversky-darwin-x64"
      sha256 "47b30889128786b1dbfc935b2a090a217b6eb27790c33131ff199446a9624b63"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.226/oversky-linux-arm64"
      sha256 "3e3da3aebe107190b691d85cdfee368d3f4a21a03527b18308050fac4bf8b73b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.226/oversky-linux-x64"
      sha256 "e3107999b7355454089c0e8684275f474d820a6e9594db22b35784cacbce5108"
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

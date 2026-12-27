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
#   0.8.289                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.289/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   4635f18521339fb563624b53b736cb75450805759686b0518c78118733a1607e       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.289/oversky-darwin-x64, fea96b7648247c87887ec35adff458e6baee0a6cd779c9ab8700b62a92ea997a
#   https://updates.skrr.ai/daemon/releases/0.8.289/oversky-linux-x64,  a0ef3bf7ab74337238112ae37bf74623ab441b493e3cc7786aaaba873e215217
#   https://updates.skrr.ai/daemon/releases/0.8.289/oversky-linux-arm64, 5aa82050bb9a9e39aac0a0141f61f46457a8fcfb10757a98b5702e7936db9554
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
  version "0.8.289"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.289/oversky-darwin-arm64"
      sha256 "4635f18521339fb563624b53b736cb75450805759686b0518c78118733a1607e"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.289/oversky-darwin-x64"
      sha256 "fea96b7648247c87887ec35adff458e6baee0a6cd779c9ab8700b62a92ea997a"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.289/oversky-linux-arm64"
      sha256 "5aa82050bb9a9e39aac0a0141f61f46457a8fcfb10757a98b5702e7936db9554"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.289/oversky-linux-x64"
      sha256 "a0ef3bf7ab74337238112ae37bf74623ab441b493e3cc7786aaaba873e215217"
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

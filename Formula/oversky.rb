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
#   0.8.297                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.297/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   3205fa291d0211ba7622dfacdb834608cf6c8bc7285b8678a4492d7163d9a7e7       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.297/oversky-darwin-x64, a0922de16fe7deedba0b6cd34072b785a6aeb5cbc6d121e49fecb5e7594d7de9
#   https://updates.skrr.ai/daemon/releases/0.8.297/oversky-linux-x64,  4d074a68c985091b829a47321233692f0909f8e9661588c6339e7f2356123f8e
#   https://updates.skrr.ai/daemon/releases/0.8.297/oversky-linux-arm64, dcfa60259a2074e1870028e34e778c1b9819168d7c86baf86e2e5a4ed60cfada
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
  version "0.8.297"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.297/oversky-darwin-arm64"
      sha256 "3205fa291d0211ba7622dfacdb834608cf6c8bc7285b8678a4492d7163d9a7e7"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.297/oversky-darwin-x64"
      sha256 "a0922de16fe7deedba0b6cd34072b785a6aeb5cbc6d121e49fecb5e7594d7de9"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.297/oversky-linux-arm64"
      sha256 "dcfa60259a2074e1870028e34e778c1b9819168d7c86baf86e2e5a4ed60cfada"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.297/oversky-linux-x64"
      sha256 "4d074a68c985091b829a47321233692f0909f8e9661588c6339e7f2356123f8e"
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

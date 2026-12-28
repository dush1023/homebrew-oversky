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
#   0.8.295                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.295/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   dcbfd916d818131abb9462bcda71e10abfd77756fcee3af15562fb65b90a79ed       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.295/oversky-darwin-x64, 33c115699e54c3ba974f8bb13838e5fa67e080215ce76436f434090612f581d2
#   https://updates.skrr.ai/daemon/releases/0.8.295/oversky-linux-x64,  b289258193f218a2ea7ba10c91fb2d17895e0291b95a9ef50c3226e3a8102c0b
#   https://updates.skrr.ai/daemon/releases/0.8.295/oversky-linux-arm64, 36c37141cbe29cae76f6da73b5eb10ddd6957d9bd4295996c0d221032f8d895a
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
  version "0.8.295"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.295/oversky-darwin-arm64"
      sha256 "dcbfd916d818131abb9462bcda71e10abfd77756fcee3af15562fb65b90a79ed"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.295/oversky-darwin-x64"
      sha256 "33c115699e54c3ba974f8bb13838e5fa67e080215ce76436f434090612f581d2"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.295/oversky-linux-arm64"
      sha256 "36c37141cbe29cae76f6da73b5eb10ddd6957d9bd4295996c0d221032f8d895a"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.295/oversky-linux-x64"
      sha256 "b289258193f218a2ea7ba10c91fb2d17895e0291b95a9ef50c3226e3a8102c0b"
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

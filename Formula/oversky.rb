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
#   0.8.262                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.262/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   71e359fd54a33948878621ef4710e9a7c3cc13be06e2fd285963141ee2fa6494       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.262/oversky-darwin-x64, 7eb577f3c6fcb98587660a270303c4de0590879b5e4d5ba2db0b3611c95def39
#   https://updates.skrr.ai/daemon/releases/0.8.262/oversky-linux-x64,  f3f299c09f932ef5e7941928545a0f23b56a51037948dc9eea195e1764a09eee
#   https://updates.skrr.ai/daemon/releases/0.8.262/oversky-linux-arm64, 66fbb4f8b9932b350601d5c7b07e21b75abd365cbf12626582c2b9e1f3f72014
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
  version "0.8.262"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.262/oversky-darwin-arm64"
      sha256 "71e359fd54a33948878621ef4710e9a7c3cc13be06e2fd285963141ee2fa6494"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.262/oversky-darwin-x64"
      sha256 "7eb577f3c6fcb98587660a270303c4de0590879b5e4d5ba2db0b3611c95def39"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.262/oversky-linux-arm64"
      sha256 "66fbb4f8b9932b350601d5c7b07e21b75abd365cbf12626582c2b9e1f3f72014"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.262/oversky-linux-x64"
      sha256 "f3f299c09f932ef5e7941928545a0f23b56a51037948dc9eea195e1764a09eee"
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

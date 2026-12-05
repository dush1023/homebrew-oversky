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
#   0.8.229                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.229/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   cafd298866034eec802b4ce00fef41e2e06f1fd34119909e42802e20d3074dd2       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.229/oversky-darwin-x64, df16eb25758940869903ce899d996128ba9d7e075bdc551837c8de96b8125adb
#   https://updates.skrr.ai/daemon/releases/0.8.229/oversky-linux-x64,  239930c4efc0be3e032840959d604f49c856ffb68cdc6ce3b5ddc16b14c7f13f
#   https://updates.skrr.ai/daemon/releases/0.8.229/oversky-linux-arm64, ca0eca0f35e17cd3999053c2405b8687031999d8f96556002d218e4738faf43a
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
  version "0.8.229"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.229/oversky-darwin-arm64"
      sha256 "cafd298866034eec802b4ce00fef41e2e06f1fd34119909e42802e20d3074dd2"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.229/oversky-darwin-x64"
      sha256 "df16eb25758940869903ce899d996128ba9d7e075bdc551837c8de96b8125adb"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.229/oversky-linux-arm64"
      sha256 "ca0eca0f35e17cd3999053c2405b8687031999d8f96556002d218e4738faf43a"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.229/oversky-linux-x64"
      sha256 "239930c4efc0be3e032840959d604f49c856ffb68cdc6ce3b5ddc16b14c7f13f"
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

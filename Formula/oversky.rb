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
#   0.8.283                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.283/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   03c303fe07a683f8aa0d8c73cb7cdc6b4150f668a35c26355e6218eef76fdd0c       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.283/oversky-darwin-x64, 10bd906d9a19267af59c70e8ec26c4729aace87e58d1185b1e6a4ee59b0f9a5e
#   https://updates.skrr.ai/daemon/releases/0.8.283/oversky-linux-x64,  6544b35580f61122b4a73cf8fda8830a9992c6d95ce27223824bea7beeb721d7
#   https://updates.skrr.ai/daemon/releases/0.8.283/oversky-linux-arm64, 3b0f85b5a3e7104e1afaf2b5e07ec38e36b71a0da43f0a011077eeacf6c79e8b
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
  version "0.8.283"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/oversky-darwin-arm64"
      sha256 "03c303fe07a683f8aa0d8c73cb7cdc6b4150f668a35c26355e6218eef76fdd0c"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/oversky-darwin-x64"
      sha256 "10bd906d9a19267af59c70e8ec26c4729aace87e58d1185b1e6a4ee59b0f9a5e"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/oversky-linux-arm64"
      sha256 "3b0f85b5a3e7104e1afaf2b5e07ec38e36b71a0da43f0a011077eeacf6c79e8b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/oversky-linux-x64"
      sha256 "6544b35580f61122b4a73cf8fda8830a9992c6d95ce27223824bea7beeb721d7"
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

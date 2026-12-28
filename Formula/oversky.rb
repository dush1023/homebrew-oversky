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
#   0.8.292                — numeric version, no leading "v" (e.g. 0.2.3)
#   https://updates.skrr.ai/daemon/releases/0.8.292/oversky-darwin-arm64       — CloudFront feed URL for oversky-darwin-arm64
#   64cba4a1d690bccddd3b7e419a33eec9144f4bcb7fd1e2742eb6b7c322dc643c       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.292/oversky-darwin-x64, 7eb883dcf7d7689bd846fcdd8f198726b827a3e0457ed8ab31c784b409c1a8ac
#   https://updates.skrr.ai/daemon/releases/0.8.292/oversky-linux-x64,  b72ed97b79f325108a6bec51cc57fd88f025c26ebc5288206a286de30a29130b
#   https://updates.skrr.ai/daemon/releases/0.8.292/oversky-linux-arm64, 7e17507caf81dccc2d1a8bdb1ae4bd6ff1d411cc3c98df122162e40d006034ab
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
  version "0.8.292"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.292/oversky-darwin-arm64"
      sha256 "64cba4a1d690bccddd3b7e419a33eec9144f4bcb7fd1e2742eb6b7c322dc643c"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.292/oversky-darwin-x64"
      sha256 "7eb883dcf7d7689bd846fcdd8f198726b827a3e0457ed8ab31c784b409c1a8ac"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.292/oversky-linux-arm64"
      sha256 "7e17507caf81dccc2d1a8bdb1ae4bd6ff1d411cc3c98df122162e40d006034ab"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.292/oversky-linux-x64"
      sha256 "b72ed97b79f325108a6bec51cc57fd88f025c26ebc5288206a286de30a29130b"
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

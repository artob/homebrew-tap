class Edky < Formula
  desc "Convert Ed25519 public keys between various encoding formats"
  homepage "https://edky.dev"
  url "https://github.com/artob/edky/archive/refs/tags/0.1.1.tar.gz"
  sha256 "74933e82ab99c0d78fa97cd91426b504b79473f986a8698f2305f5ddeb3c4f99"
  license "Unlicense"
  head "https://github.com/artob/edky.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "3abff01933c2142775db73fb903d68efef53a232bc7adce94dfc942733cb20dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4bf0a4864d673e66eb4a3c531e1f48e788f369f02e291d7ca4d5f10b20b577a0"
    sha256 cellar: :any,                 arm64_linux:   "8b271a5176486bd1ca55bcf9010cc4bc484c737c33769da0d0b04275cfe2af96"
    sha256 cellar: :any,                 x86_64_linux:  "8247bb1fd318a573966954469b9c7b910efa3308e63b3ff75d7045d9c3fa15b1"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--features=cli", *std_cargo_args(path: "rust")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/edky --version")

    # The public key of the first test vector of RFC 8032.
    key = "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a"
    assert_equal "FVen3X669xLzsi6N2V91DoiyzHzg1uAgqiT8jZ9nS96Z",
                 shell_output("#{bin}/edky convert --to base58 #{key}").chomp
  end
end

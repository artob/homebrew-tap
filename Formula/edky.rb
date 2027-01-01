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

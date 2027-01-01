class Readmer < Formula
  desc "Compose README.md files from Liquid or Jinja2 templates"
  homepage "https://readmer.dev"
  url "https://github.com/artob/readmer/archive/refs/tags/0.1.0.tar.gz"
  sha256 "46b92540c65c479c00f65f5865a319d3af6705a5752329a61e329bc3f23a1256"
  license "Unlicense"
  head "https://github.com/artob/readmer.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "3d0307f2d0c643da96b12a3db3423f51e449b59590d37aaff14a6b090381f607"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "eaaffac95e6b31e265a0b2c5483948d26646730aa81b293d400f7c45fd0084d0"
    sha256 cellar: :any,                 arm64_linux:   "9ce55491ccc7723a44e455d7790d9fd597fa85c0ce2ec3696a66077652d24128"
    sha256 cellar: :any,                 x86_64_linux:  "7677b136d273fd594b63c6a59c0f7eb01b06ce66c75ab70a45122079a0e6663e"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--features=cli", *std_cargo_args(path: "rust")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/readmer --version")

    # Readmer 0.1.0 runs only in a Git repository.
    system "git", "init", "--quiet"
    (testpath/".config/readmer/README.md.liquid").write "Hello, {{ name | upcase }}!\n"
    assert_equal "Hello, HOMEBREW!\n", shell_output("#{bin}/readmer render --define name=Homebrew")
  end
end

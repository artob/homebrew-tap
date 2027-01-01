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

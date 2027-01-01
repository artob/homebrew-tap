class Engross < Formula
  desc "Convert Markdown into legal PDFs"
  homepage "https://github.com/artob/engross"
  url "https://github.com/artob/engross/archive/refs/tags/0.0.3.tar.gz"
  sha256 "7fe28b86d58744a2d7b659b1b0f109f606935c1b50b08ab5bbcf452bd5545eff"
  license "Unlicense"
  head "https://github.com/artob/engross.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "33be7eec8f5193a2e09a4f04b56cc5da209cfef4504d22e6e3d7188d8b7596b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "56e7bdeff7a542058c4735bbaae2681634e7b46411733ca717a4098a32d955ff"
    sha256 cellar: :any,                 arm64_linux:   "9193283819de34ae74169533dc4c2cf351343c0783c86030f61755cc72135d1a"
    sha256 cellar: :any,                 x86_64_linux:  "433fc6be04785632ad541a7da7822cb323e771c386856182461d400b3368d84a"
  end

  depends_on "rust" => :build
  # To sign a document and to attach PDFs to it, where engross's own release
  # binaries build in qpdf's library instead.
  depends_on "qpdf"

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/engross --version")

    (testpath/"agreement.md").write <<~MARKDOWN
      # Agreement

      This Agreement is made as of [effective date].

      Signature: [signature]\\
      Name: Ada Lovelace\\
      Date: [date]
    MARKDOWN
    output = shell_output("#{bin}/engross agreement.md --set 'effective date=January 5, 2027' " \
                          "--sign 'Ada Lovelace' --date 2027-01-05 2>&1")
    assert_match "nothing open, signed for Ada Lovelace on January 5, 2027", output
    assert_equal "%PDF", File.read(testpath/"agreement.pdf", 4)
  end
end

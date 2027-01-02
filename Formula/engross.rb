class Engross < Formula
  desc "Convert Markdown into legal PDFs"
  homepage "https://github.com/artob/engross"
  url "https://github.com/artob/engross/archive/refs/tags/0.1.0.tar.gz"
  sha256 "89d53ef0ad4844327432c69ea29bd485ff68df26bc7ca0eb2502c3412cf35e29"
  license "Unlicense"
  head "https://github.com/artob/engross.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "f6f67bc9d2344e5ee1a06c5e6616f0c5ef5dcbd458f285b3daace7ec16c3bb2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "9ae11ae06d65e5d2038c8f580f1d3295997f59145321a805c386b2d84948fc42"
    sha256 cellar: :any,                 arm64_linux:   "75f1546873d191872d5f83f94b4ddda0763d3164991daa21cb7a34749b6f022b"
    sha256 cellar: :any,                 x86_64_linux:  "8412e4e03fc83359547d4d23162b6b4377b3b883c1f781dd0fc640fb8a5f9ec3"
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

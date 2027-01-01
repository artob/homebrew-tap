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

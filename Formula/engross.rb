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
    manifest_sha256 "df39dd3c7c871da0a47a7c3ff8b1fbe870c06d9c80ead28061a1683ddd756a57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5f047ed9a87e075e723e689a9b41daea6965b2483fd3264a3ff60ca7ea614166"
    sha256 cellar: :any,                 arm64_linux:   "21abb6939b6495a5504d6705fab645ee90682ad61a08ff7b6b873f07a1400227"
    sha256 cellar: :any,                 x86_64_linux:  "66ac96713b9d2eec319511889ff02560f5a9dfe55c17714c29af23cd2b4d446c"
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

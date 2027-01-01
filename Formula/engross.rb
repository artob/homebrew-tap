class Engross < Formula
  desc "Convert Markdown into legal PDFs"
  homepage "https://github.com/artob/engross"
  url "https://github.com/artob/engross/archive/refs/tags/0.0.6.tar.gz"
  sha256 "1e2cf49645f483122c1cdc7d14e257afb1b2152b6f185385afd82895c1f4ed9c"
  license "Unlicense"
  head "https://github.com/artob/engross.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "1a56b7768d75b298d94ae4b3aedc8b0541bc72a1c91baa255b1dfdf3b79c97c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "ca88b10ca7149bb6e4ea1401edaf2f5e5219094ea1834ced84f4f5441a5e2242"
    sha256 cellar: :any,                 arm64_linux:   "52800dd16fbb8b0be01ba2b13aaa5689522775909e87449ea887bd2d7abe5c98"
    sha256 cellar: :any,                 x86_64_linux:  "a2836f9a8b9fe057acf70103a92299013b5eaf2dcd491d2bf3f20eede334284c"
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

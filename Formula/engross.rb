class Engross < Formula
  desc "Convert Markdown into legal PDFs"
  homepage "https://github.com/artob/engross"
  url "https://github.com/artob/engross/archive/refs/tags/0.0.5.tar.gz"
  sha256 "2f9acfbc6436ef26f121f498fb3d1b7975ce9c7cd82d1d36b4687c42073d9c84"
  license "Unlicense"
  head "https://github.com/artob/engross.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/artob/tap"
    manifest_sha256 "2b66c2164c4836aecbff3e3998cc6d717ff2693e8fc77ef83370cd634c09b9e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "8575e9187487f21508a7c874a5c4e09e841813624495ccbc6f858ddd521f65f0"
    sha256 cellar: :any,                 arm64_linux:   "922bdfb372da7776bacffa8891884577ce289375e22c9b8243da18cc7c9c2140"
    sha256 cellar: :any,                 x86_64_linux:  "269bd18dba9cc6951748b9fac725123961df929137ecd1e8587c384c7d644137"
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

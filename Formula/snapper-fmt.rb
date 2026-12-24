class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.1/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "aec99c9e16123ad95c68e81967e97a6d5dd2b914b2c3bcc9df5803ef30376955"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.1/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "2a0bf93f95b2bc63cfe4e661e4bf1aaae44f9da88b88f8c5c775d353ec334688"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.1/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "f594bcc628af753d45d7a82cd17b46f62b50eade4a82ed954b7ee9348faadcde"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.1/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "606b534664b11eaf6a20a4fe30be5e6633d0c1b2de01ea166c3e1999159288aa"
    end
  end

  def install
    bin.install "snapper", "snapper-fmt"
  end

  test do
    (testpath/"note.md").write "One sentence. Another one, as Dr. Smith said.\n"
    assert_equal "One sentence.\nAnother one, as Dr. Smith said.\n", shell_output("#{bin}/snapper note.md")
    shell_output("#{bin}/snapper --check note.md", 1)
    assert_match version.to_s, shell_output("#{bin}/snapper-fmt --version")
  end
end

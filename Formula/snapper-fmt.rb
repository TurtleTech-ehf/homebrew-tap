class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.7/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "99613bcdae6fe651470f033f806e5ce0bf55fac05b6e420b7cca79f3027ad9f4"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.7/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "dfe4add8c4af0bd29b5a25594c683758e5f1724caf2d179a8bb11984b06b8185"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.7/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "8e8525ece46259bba1c0de63f2d7ab1d968c71eb199c7f9b491d71a29429266d"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.7/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "179cedde3bc2f90f6ce0bbcda9481e4484d395e1834f6539d7547cf21a3dce57"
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

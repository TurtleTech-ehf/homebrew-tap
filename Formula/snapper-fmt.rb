class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.2/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "47f2dba4968583f3999f25eca5ed6bcd6b918429572721ae90e151c2d982f2c3"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.2/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "2ad212db48b4d35777d44d44313efd470b21f5072bd90468f76b6917b5933624"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.2/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "a683100c952ab21dcafba51f161adafc376366b00c69ed53e0a9bc8075dbcbe2"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.2/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "1ded2ae8f817796e99c91c109b18ddbb3972c7ebf200b248cac5591c63ce6cd9"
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

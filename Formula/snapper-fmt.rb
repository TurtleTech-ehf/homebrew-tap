class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.6/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "28af65094b9e2919e823da30449768539115d5439382b9efd679439cd27a07cb"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.6/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "2ea9364510bb114b16143f0dbb9ed12620ab5e4232860f0f4b694c3e2805d5dc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.6/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "5d93f55a5c0ccf251d0dfcfb00fd6641316f1398f8690a6ccfbfcdd15cc4df58"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.6/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "8aa562569eb172c1904a644d4e077e2f5a96542ae5440a82addff779cdd2e6db"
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

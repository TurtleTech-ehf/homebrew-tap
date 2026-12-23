class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.0/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "4bc17bfc5d15c5e2b2abd0307f3874281624160aa6cbd7498e062d777f821e5e"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.0/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "41db5ab49d3d44e0ebed8660bea04c8fb86e352936cdc7fe3ef2bb2611c27fc2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.0/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "0dbf21642e7e3585af1544abf3126e3289124121cc0494a399d33e2faa95d9fd"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.0/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "4f2821f8e88f7a0541ff596f4d59c818ac5a189166f1500cf9e53c125820aaf9"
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

class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.4/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "56ae04782740dbbe110d715e3b54d5ac6e73efcaf055f75c4566baedcc423d8a"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.4/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "b0656b40ba3109b613446a3743c6f0a584213bd3443800766f98b55ec941e995"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.4/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "a885d595e8a52cbfac479866770c36d23604b62d57854bbc51a21226be1a7ada"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.4/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "faf75c8b4c524ee3b86a6df69e64359d750855bd8ed5bfda885009dc4913c649"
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

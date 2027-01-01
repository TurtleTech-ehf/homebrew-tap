class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.15.0/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "04f3fbd04a2c466f8587de9a6e4bc2a1d0e8d46cca4c270982c60498d8d25b23"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.15.0/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "43fe049c1b6d41292fe15d955647697822e405f7d89b2b776e39f34945e6cc04"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.15.0/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "1761b1d9c169215a19bcf0c026aa8388a00c55a3fef34ba880a7cbb16c33b1ba"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.15.0/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "93983a1879781e53b7af94944b710fa0318332108ead526c76bf9d5e1100eca1"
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

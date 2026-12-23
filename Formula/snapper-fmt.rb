class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "4519a8890ea307baa570334cd713888174e44d6c69da22ed3ff09ab48173384d"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "75a4f336bc601e069d627f6310d685583d9d3083c2297a26db69ff0b0fdf1153"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "ce1cbd9f8394379545d9c038b2506b465c4d68e979a940f1dd3dcc43478b8491"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "c1acc58060e80d75c2f742ea0a5904d1629cbf577046fbf771b1b18a4445b123"
    end
  end

  def install
    bin.install "snapper", "snapper-fmt", "snapper-gen-docs"
  end

  test do
    (testpath/"note.md").write "One sentence. Another one, as Dr. Smith said.\n"
    assert_equal "One sentence.\nAnother one, as Dr. Smith said.\n", shell_output("#{bin}/snapper note.md")
    shell_output("#{bin}/snapper --check note.md", 1)
    assert_match version.to_s, shell_output("#{bin}/snapper-fmt --version")
  end
end

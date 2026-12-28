class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown and other prose"
  homepage "https://snapper.turtletech.us"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.3/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "49a77d56605bff9cb76528acacbd353b5f02cc719ca35f4d4081bfbb3ee82c58"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.3/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "a21b9b3c87233cc2d6c8ab9974b6cf1fe81342d586829f8b78499d16bf1956dc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.3/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "70257b11148fccf97db91b92b8861406b3da0e6209d45828958b03beb835b1fb"
    end
    on_intel do
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.14.3/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "79197e5df6ca3b14baa59f34785b982a3c2dfde7afd0f1f169d4ef8272fd11c7"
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

class SnapperFmt < Formula
  desc "Semantic line break formatter for Org, LaTeX, Markdown, RST, Typst, AsciiDoc, and plaintext"
  homepage "https://snapper.turtletech.us"
  version "0.13.5"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-aarch64-apple-darwin.tar.xz"
      sha256 "4519a8890ea307baa570334cd713888174e44d6c69da22ed3ff09ab48173384d"
    end
    if Hardware::CPU.intel?
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-x86_64-apple-darwin.tar.xz"
      sha256 "75a4f336bc601e069d627f6310d685583d9d3083c2297a26db69ff0b0fdf1153"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "ce1cbd9f8394379545d9c038b2506b465c4d68e979a940f1dd3dcc43478b8491"
    end
    if Hardware::CPU.intel?
      url "https://github.com/TurtleTech-ehf/snapper/releases/download/v0.13.5/snapper-fmt-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "c1acc58060e80d75c2f742ea0a5904d1629cbf577046fbf771b1b18a4445b123"
    end
  end
  license "MIT"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":               {},
    "aarch64-unknown-linux-gnu":          {},
    "aarch64-unknown-linux-musl-dynamic": {},
    "aarch64-unknown-linux-musl-static":  {},
    "x86_64-apple-darwin":                {},
    "x86_64-pc-windows-gnu":              {},
    "x86_64-unknown-linux-gnu":           {},
    "x86_64-unknown-linux-musl-dynamic":  {},
    "x86_64-unknown-linux-musl-static":   {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "snapper", "snapper-fmt", "snapper-gen-docs"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "snapper", "snapper-fmt", "snapper-gen-docs"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "snapper", "snapper-fmt", "snapper-gen-docs"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "snapper", "snapper-fmt", "snapper-gen-docs"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  test do
    (testpath/"note.md").write "One sentence. Another one, as Dr. Smith said.\n"
    assert_equal "One sentence.\nAnother one, as Dr. Smith said.\n", shell_output("#{bin}/snapper note.md")
    shell_output("#{bin}/snapper --check note.md", 1)
    assert_match version.to_s, shell_output("#{bin}/snapper-fmt --version")
  end
end

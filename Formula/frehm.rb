class Frehm < Formula
  desc "Local command-line video editor with JSON timelines and incremental rendering"
  homepage "https://github.com/sunseol/frehm-cli"
  version "0.1.0-beta.1"
  license "LicenseRef-Frehm-Source-Available-1.0"
  revision 2

  on_macos do
    url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-3/frehm-core-macos-arm64.tar.gz"
    sha256 "9015719e1c20d56e0257e1562e23d8b367e35d2c90d6fc636e3536d9133209ca"

    depends_on arch: :arm64
    depends_on macos: :monterey
  end

  on_linux do
    on_intel do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-3/frehm-core-linux-x86_64.tar.gz"
      sha256 "f9f69c20e8ce17cb30e7e3a1afbb9c5c9e95babb2de225e9171d63dc449ce9af"
    end
    on_arm do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-3/frehm-core-linux-arm64.tar.gz"
      sha256 "d4b9b4fb02e7a7a7b3d95b1e1341a98bd930675e90fc7b675b33b59fef0adc7a"
    end
  end

  depends_on "pkgconf" => :build
  depends_on "ffmpeg"

  def install
    bin.mkpath
    system "sh", "link.sh", bin/"frehm"
    pkgshare.install "REVISION", "RUST_VERSION", "THIRD_PARTY_NOTICES.md", "COPYRIGHT-library.html", "licenses"
  end

  def caveats
    <<~EOS
      Run frehm in a terminal to choose a video and add a caption.
      After editing, open the full MP4 path shown in the terminal.
    EOS
  end

  test do
    assert_equal "frehm #{version}", shell_output("#{bin}/frehm --version").strip
    assert_match "Interactive first edit", shell_output("#{bin}/frehm --help")
    system bin/"frehm", "demo", "--fast", "--output-dir", testpath/"demo"
    system bin/"frehm", "validate", testpath/"demo/project.json", "--check-assets"
    assert_path_exists testpath/"demo/demo_final.mp4"
    system bin/"frehm", "start", testpath/"demo/demo_final.mp4", "--text", "First cut"
    system bin/"frehm", "validate", testpath/"frehm-edit/project.json", "--check-assets"
    assert_path_exists testpath/"frehm-edit/final.mp4"
    assert_path_exists testpath/"frehm-edit/preview.png"
  end
end

class Frehm < Formula
  desc "Local command-line video editor with JSON timelines and incremental rendering"
  homepage "https://github.com/sunseol/frehm-cli"
  version "0.1.0-beta.1"
  license "LicenseRef-Frehm-Source-Available-1.0"
  revision 1

  on_macos do
    url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-2/frehm-core-macos-arm64.tar.gz"
    sha256 "3bc784babffc02cc1364a4cae687c2c5f3327f7fb820aaec761a481cd9b014e4"

    depends_on arch: :arm64
    depends_on macos: :monterey
  end

  on_linux do
    on_intel do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-2/frehm-core-linux-x86_64.tar.gz"
      sha256 "03b824fcc31aeb224651856668867e18f8ed19f7e581148bb415368c5b192758"
    end
    on_arm do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-2/frehm-core-linux-arm64.tar.gz"
      sha256 "a1b81a10cee05f8e7d8ca70b5cd04067e379a1c9c3db0de5cf224bfe343643d1"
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
      Try your own video in a writable folder
        frehm start "my video.mov" --text "Day one"
      Open frehm-edit/final.mp4 to watch your first cut.
    EOS
  end

  test do
    assert_equal "frehm #{version}", shell_output("#{bin}/frehm --version").strip
    system bin/"frehm", "demo", "--fast", "--output-dir", testpath/"demo"
    system bin/"frehm", "validate", testpath/"demo/project.json", "--check-assets"
    assert_path_exists testpath/"demo/demo_final.mp4"
    system bin/"frehm", "start", testpath/"demo/demo_final.mp4", "--text", "First cut"
    system bin/"frehm", "validate", testpath/"frehm-edit/project.json", "--check-assets"
    assert_path_exists testpath/"frehm-edit/final.mp4"
    assert_path_exists testpath/"frehm-edit/preview.png"
  end
end

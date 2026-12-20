class Frehm < Formula
  desc "Local command-line video editor with JSON timelines and incremental rendering"
  homepage "https://github.com/sunseol/frehm-cli"
  version "0.1.0-beta.1"
  license "LicenseRef-Frehm-Source-Available-1.0"

  on_macos do
    url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-1/frehm-core-macos-arm64.tar.gz"
    sha256 "bf628a0b69e8cb1ccbd6e6b3305449e87496b97ec1a118f32a4c025e11f8b440"

    depends_on arch: :arm64
    depends_on macos: :monterey
  end

  on_linux do
    on_intel do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-1/frehm-core-linux-x86_64.tar.gz"
      sha256 "0144bba4b54e16663773e8046e2ff1105152aed21959de701b5c5da3e7d00c11"
    end
    on_arm do
      url "https://github.com/sunseol/homebrew-tap/releases/download/frehm-core-v0.1.0-beta.1-1/frehm-core-linux-arm64.tar.gz"
      sha256 "e1383845bbd63ab3736dda8f5a611c9591057c2d4d8593873864556e45208296"
    end
  end

  depends_on "pkgconf" => :build
  depends_on "ffmpeg"

  def install
    bin.mkpath
    system "sh", "link.sh", bin/"frehm"
    pkgshare.install "REVISION", "RUST_VERSION", "THIRD_PARTY_NOTICES.md", "COPYRIGHT-library.html", "licenses"
  end

  test do
    assert_equal "frehm #{version}", shell_output("#{bin}/frehm --version").strip
    system bin/"frehm", "demo", "--fast", "--output-dir", testpath/"demo"
    system bin/"frehm", "validate", testpath/"demo/project.json", "--check-assets"
    assert_path_exists testpath/"demo/demo_final.mp4"
  end
end

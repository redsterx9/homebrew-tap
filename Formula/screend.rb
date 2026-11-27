class Screend < Formula
  desc "Record your Mac's own audio with the built-in screen recorder"
  homepage "https://github.com/redsterx9/mac-screen-audio"
  url "https://github.com/redsterx9/mac-screen-audio/archive/refs/tags/v0.2.3.tar.gz"
  sha256 "feb29aec85e3145f9ef16ae121a6e560e7d71962f40dcaf4d49ab7d426a1b2f4"
  license "MIT"
  head "https://github.com/redsterx9/mac-screen-audio.git", branch: "main"

  # Core Audio process taps landed in macOS 14.2.
  depends_on xcode: ["15.0", :build]
  depends_on macos: :sonoma

  def install
    # The sandbox blocks the linker flags that embed Info.plist into the binary, and without
    # that plist macOS has no usage description to show when it asks for permission.
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/screend"
  end

  service do
    # A Core Audio process tap dies with the process that created it, so screend has to stay
    # resident for the virtual device to exist.
    run [opt_bin/"screend", "on"]
    keep_alive true
    log_path var/"log/screend.log"
    error_log_path var/"log/screend.log"
  end

  def caveats
    <<~EOS
      screend needs the Screen & System Audio Recording permission. Without it a
      Core Audio tap is created successfully but hands back silence, with no error:
        screend permission

      Start the virtual audio device:
        brew services start screend

      Then record with Cmd+Shift+5:
        Options -> Microphone -> "Screen Recording Audio"

      To include your microphone in the same track instead:
        brew services stop screend
        screend on --mic

      To run one app's audio through a DAW as a live input:
        screend apps
        screend daw --app Spotify --with <your-interface-UID>

      screend does not change your default output device, default input device,
      or audio interface configuration. Confirm any time with:
        screend status
    EOS
  end

  test do
    assert_match "screend #{version}", shell_output("#{bin}/screend version")
    assert_match "Input devices:", shell_output("#{bin}/screend list")
  end
end

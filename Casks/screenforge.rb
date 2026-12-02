# Homebrew cask for ScreenForge — lives in zot24/homebrew-tap as
# Casks/screenforge.rb.
#
#   brew install zot24/tap/screenforge
#
# Signed and notarized macOS DMG and the portable Linux x86_64 tar.gz, published
# at https://dl.screenforge.studio. .github/workflows/screenforge.yml reads
# https://screenforge.studio/changelog/feed.xml every six hours and bumps this
# cask when the feed lists a newer version.
cask "screenforge" do
  version "0.1.71"
  sha256 arm:          "b5154b45945844d5e6bde2814a45afef54cc8c37da8c8f76f20452824e449507",
         x86_64_linux: "fe07d53168cec694c2a961f00ad4c9c58cf49d9830dfd4a6cd5aea94b2400f8c"

  on_macos do
    url "https://dl.screenforge.studio/v#{version}/ScreenForge-#{version}.dmg"

    depends_on arch: :arm64
    depends_on macos: :sonoma

    app "ScreenForge.app"
    binary "#{appdir}/ScreenForge.app/Contents/MacOS/sf", target: "screenforge-cli"
  end
  on_linux do
    url "https://dl.screenforge.studio/v#{version}/ScreenForge-#{version}-linux-x86_64.tar.gz"

    depends_on arch: :x86_64

    binary "ScreenForge/screenforge"
    binary "ScreenForge/sf", target: "screenforge-cli"

    # libpipewire-0.3.so.0 is a hard DT_NEEDED with no RPATH, and `brew shellenv`
    # does not set LD_LIBRARY_PATH, so `depends_on formula: "pipewire"` would
    # install the formula but the bundled binary still would not find the
    # library. The .deb depends on the system client lib, which talks to the
    # session PipeWire daemon. Fail the install with the exact apt/dnf command
    # instead of only a caveat, which is easy to miss.
    # Homebrew 7 prefers preflight_steps, but that stanza cannot run a library
    # check (generated_script is written after preflight_steps). A Ruby
    # preflight block is still allowed in a third-party tap.
    preflight do
      so_packages = {
        "libgtk-3.so.0"        => { apt: "libgtk-3-0t64", dnf: "gtk3" },
        "libasound.so.2"       => { apt: "libasound2t64", dnf: "alsa-lib" },
        "libpipewire-0.3.so.0" => { apt: "libpipewire-0.3-0t64", dnf: "pipewire-libs" },
        "libXtst.so.6"         => { apt: "libxtst6", dnf: "libXtst" },
        "libxkbcommon.so.0"    => { apt: "libxkbcommon0", dnf: "libxkbcommon" },
      }
      lines = []

      glibc = ::Utils.popen_read("/usr/bin/ldd", "--version")[/ (\d+\.\d+)/, 1] if File.executable?("/usr/bin/ldd")
      if glibc.nil? || Version.new(glibc) < "2.39"
        found = glibc ? "; this system has #{glibc}" : ""
        lines << "ScreenForge needs glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40)#{found}."
      end

      missing = []
      staged_bin = staged_path/"ScreenForge/screenforge"
      if File.executable?("/usr/bin/ldd") && staged_bin.exist?
        ldd_out = ::Utils.popen_read("/usr/bin/ldd", staged_bin.to_s)
        missing = ldd_out.scan(/^\s*(\S+) => not found/).flatten
      elsif File.executable?("/sbin/ldconfig")
        cache = ::Utils.popen_read("/sbin/ldconfig", "-p")
        present = cache.scan(/^\s*(\S+) \(/).flatten
        missing = so_packages.keys - present
      end

      if missing.any?
        apt = missing.filter_map { |so| so_packages.dig(so, :apt) }.uniq
        dnf = missing.filter_map { |so| so_packages.dig(so, :dnf) }.uniq
        lines << "ScreenForge cannot start without #{missing.join(", ")}."
        if apt.any?
          lines << "On Debian or Ubuntu:"
          lines << "  sudo apt install #{apt.join(" ")}"
        end
        if dnf.any?
          lines << "On Fedora:"
          lines << "  sudo dnf install #{dnf.join(" ")}"
        end
      end

      odie lines.join("\n") if lines.any?
    end

    # Printed on `brew info` when this machine lacks something the binaries
    # load. When ldd or ldconfig cannot be read, every requirement is listed.
    caveats do
      packages = {
        "libgtk-3.so.0"        => "libgtk-3-0t64",
        "libasound.so.2"       => "libasound2t64",
        "libpipewire-0.3.so.0" => "libpipewire-0.3-0t64",
        "libXtst.so.6"         => "libxtst6",
        "libxkbcommon.so.0"    => "libxkbcommon0",
      }
      glibc = ::Utils.popen_read("/usr/bin/ldd", "--version")[/ (\d+\.\d+)/, 1] if File.executable?("/usr/bin/ldd")
      cache = File.executable?("/sbin/ldconfig") ? ::Utils.popen_read("/sbin/ldconfig", "-p") : ""
      cache = cache.scan(/^\s*(\S+) \(/).flatten
      missing = packages.except(*cache)
      old_glibc = glibc.nil? || Version.new(glibc) < "2.39"

      lines = []
      if old_glibc
        found = glibc ? "; this system has #{glibc}, so it will not start" : ""
        lines << "ScreenForge needs glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40)#{found}."
      end
      if missing.any?
        lines << if cache.empty?
          "ScreenForge needs the desktop's GTK 3, ALSA, PipeWire and X11 libraries."
        else
          "ScreenForge cannot find #{missing.keys.join(", ")}."
        end
        lines << "On Debian or Ubuntu:"
        lines << "  sudo apt install #{missing.values.join(" ")}"
      end
      lines.join("\n") if lines.any?
    end
  end

  name "ScreenForge"
  desc "Screen recorder and timeline editor"
  homepage "https://screenforge.studio/"

  livecheck do
    url "https://screenforge.studio/changelog/feed.xml"
    regex(%r{<title>\s*ScreenForge v?(\d+(?:\.\d+)+)\s*</title>}i)
  end
end

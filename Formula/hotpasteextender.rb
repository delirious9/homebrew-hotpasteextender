class Hotpasteextender < Formula
  include Language::Python::Virtualenv

  desc "macOS menu bar app for instant text pasting via global hotkeys"
  homepage "https://github.com/delirious9/hotpasteextender"
  url "https://github.com/delirious9/hotpasteextender/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "21000f41439ea4a8695cbf06928d591865f805431b7a64605b78a0c8c0c4ba3c"
  license "MIT"

  depends_on "python@3.11"
  depends_on :macos

  def install
    venv = virtualenv_create(libexec, "python3.11")
    venv.pip_install_and_link buildpath/"hotpaste/requirements.txt"

    # Install app files
    libexec.install "hotpaste/main.py"
    libexec.install "hotpaste/config.py"
    libexec.install "hotpaste/hotkeys.py"

    # Generate launcher script
    (bin/"hotpasteextender").write <<~EOS
      #!/bin/bash
      exec "#{libexec}/bin/python3" "#{libexec}/main.py" "$@"
    EOS

    # Install plist template
    prefix.install "hotpaste/com.hotpasteextender.app.plist"
  end

  def post_install
    plist_src = prefix/"com.hotpasteextender.app.plist"
    plist_dest = Pathname.new("#{Dir.home}/Library/LaunchAgents/com.hotpasteextender.app.plist")
    plist_content = plist_src.read
      .gsub("__PYTHON_PATH__", "#{libexec}/bin/python3")
      .gsub("__SCRIPT_PATH__", "#{libexec}/main.py")
    plist_dest.write(plist_content)
  end

  def caveats
    <<~EOS
      IMPORTANT: Grant Accessibility access to:
        #{libexec}/bin/python3

      System Preferences > Privacy & Security > Accessibility

      To start now:
        launchctl load ~/Library/LaunchAgents/com.hotpasteextender.app.plist

      It will auto-start on login.
    EOS
  end
end

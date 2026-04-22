class ClaudeCodeNotifier < Formula
  desc "macOS notifier for Claude Code with a custom icon and IDE click-through"
  homepage "https://github.com/saiso/claude-code-notifier"
  url "https://github.com/saiso/claude-code-notifier/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "7649cc32e3d51241f1701244c11edefb240b688548b7ae097e083c4d5222be04"
  license "MIT"
  head "https://github.com/saiso/claude-code-notifier.git", branch: "main"

  depends_on "librsvg" => :build
  depends_on :macos

  def install
    ENV["CCN_APP_DIR"] = libexec.to_s
    system "bash", "scripts/build.sh"

    app_path = libexec/"Claude Code Notifier.app"
    raise "build.sh did not produce #{app_path}" unless app_path.exist?

    (bin/"claude-code-notifier").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{app_path}" --args "$@"
    SH
    (bin/"claude-code-notifier").chmod 0755
  end

  def caveats
    <<~EOS
      The notifier .app is installed at:
        #{opt_libexec}/Claude Code Notifier.app

      Merge the following under "hooks" in ~/.claude/settings.json:

        "Notification": [
          {
            "matcher": "idle_prompt",
            "hooks": [
              {
                "type": "command",
                "command": "open \\"#{opt_libexec}/Claude Code Notifier.app\\" --args \\"返信待ちです\\" \\"\\" \\"idle\\""
              }
            ]
          }
        ],
        "PermissionRequest": [
          {
            "hooks": [
              {
                "type": "command",
                "command": "open \\"#{opt_libexec}/Claude Code Notifier.app\\" --args \\"コマンド確認が必要です\\" \\"\\" \\"permission\\""
              }
            ]
          }
        ]

      On the first notification macOS will ask for permission. Approve it once.

      If the notifier was previously installed from source to
      ~/.claude/apps/, run that repository's uninstall.sh first. Two .app
      copies with the same bundle identifier confuse macOS about which
      instance receives the click-through.
    EOS
  end

  test do
    assert_predicate libexec/"Claude Code Notifier.app", :exist?
    assert_predicate libexec/"Claude Code Notifier.app/Contents/MacOS/claude-code-notifier", :exist?
  end
end

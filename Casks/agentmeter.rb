# Homebrew の自前の tap 用の cask（make-release.sh が版と SHA-256 を入れて build/release/agentmeter.rb を作る）。
# tap のリポジトリ A-nkt/homebrew-tap の Casks/agentmeter.rb に置くと、利用者は
#   brew install --cask A-nkt/tap/agentmeter
# で入れられる。公式の homebrew/cask は Developer ID 署名の無いアプリを受け付けないので、自前の tap にだけ置く。
cask "agentmeter" do
  version "1.1.2"
  sha256 "295b1e33386f5d6bfdb2540b231a32fc1c4d4d927e6c6bf58465fbf91fb098e7"

  url "https://github.com/A-nkt/agentmeter/releases/download/v#{version}/AgentMeter-#{version}.zip"
  name "AgentMeter"
  desc "Menu bar meter for Claude Code, Codex and other coding-agent usage limits"
  homepage "https://a-nkt.github.io/agentmeter/"

  depends_on macos: :ventura

  app "AgentMeter.app"
  binary "#{appdir}/AgentMeter.app/Contents/MacOS/AgentMeter", target: "agentmeter"

  # Developer ID 署名が無いので、brew が付けた隔離の印を外す（外さないと「開けません」と止められる）。
  # 中身は上の sha256 で確かめたものだけ。
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{appdir}/AgentMeter.app"],
                          must_succeed: false, writable_paths: ["#{appdir}/AgentMeter.app"]
  end

  uninstall quit:       "local.agentmeter",
            login_item: "AgentMeter"

  zap trash: [
    "~/.agentmeter",
    "~/Library/Application Support/AgentMeter",
    "~/Library/Preferences/local.agentmeter.plist",
  ]

  caveats <<~EOS
    If you turned on "Use Claude Code's official usage figures", turn it off in
    AgentMeter's settings before uninstalling, or run:
      agentmeter --statusline uninstall
  EOS
end

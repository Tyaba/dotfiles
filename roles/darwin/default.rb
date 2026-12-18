include_role 'base'
# Claude Code を早めに入れ、以降の cookbook が失敗してもその環境の claude でトラブルシュートできるようにする
include_cookbook 'claude-cli'
dotfile ".tmux.conf"
dotfile '.zsh'
include_cookbook 'darwin_base'
include_cookbook 'brew'
# mac GUI tools
include_cookbook 'mas'
include_cookbook 'bitwarden'
include_cookbook 'discord'
include_cookbook 'line'
include_cookbook 'obs'
include_cookbook 'slack'
include_cookbook 'vivaldi'
include_cookbook 'raycast'
include_cookbook 'vlc'
include_cookbook 'zoom'
include_cookbook 'xquartz'
include_cookbook 'linear'
include_cookbook 'aqua-voice'
include_cookbook 'chatgpt'
include_cookbook 'visual-studio-code'
## 状況把握
include_cookbook 'htop'
include_cookbook 'karabiner-elements'
include_cookbook 'ghostty'
dotfile '.config/ghostty'
# 時間制限つきの pmset disablesleep (戻し忘れ防止)
link "#{ENV['HOME']}/.local/bin/nosleep" do
  to File.expand_path('../../../config/nosleep/nosleep.sh', __FILE__)
end
# 依存元
include_cookbook 'basic'
include_cookbook 'rust'
include_cookbook 'zsh'
include_cookbook 'fzf'
include_cookbook 'git'
include_cookbook 'mise'
include_cookbook 'go'
include_cookbook 'ssh'
# 開発系
include_cookbook 'emacs'
include_cookbook 'ghq'
include_cookbook 'gh'
include_cookbook 'colima'
include_cookbook 'docker'
# ローカル開発プロキシ基盤 (*.tyaba.test の host 名で各 devcontainer の web サーバへアクセス)
include_cookbook 'dnsmasq'
include_cookbook 'mkcert'
include_cookbook 'traefik'
include_cookbook 'gcloud'
include_cookbook 'uv'
include_cookbook 'helm'
include_cookbook 'bun'
include_cookbook 'claude'
include_cookbook 'herdr'
include_cookbook 'gemini-cli'
include_cookbook 'jq'
include_cookbook 'k6'
include_cookbook 'android_studio'
# 代替系
include_cookbook 'ripgrep'
include_cookbook 'eza'
include_cookbook 'dust'
# 便利系
include_cookbook 'gibo'
include_cookbook 'nkf'
include_cookbook 'procs'
include_cookbook 'fd'
include_cookbook 'tokei'
# mac CLI tools
include_cookbook 'gnu-sed'

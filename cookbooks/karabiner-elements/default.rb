case node[:platform]
when 'darwin'
  # Karabiner-Elements updates itself, so the Caskroom record falls behind the
  # installed app. Running `brew install` then upgrades the cask, which runs the
  # old version's uninstall scripts against the newer app and fails when those
  # scripts no longer exist. Install only when the cask is not registered.
  execute 'brew install --cask karabiner-elements' do
    not_if 'brew list --cask karabiner-elements >/dev/null 2>&1'
  end
  # karabiner-elementsの設定ファイルをリンクする
  execute 'mkdir -p $HOME/.config' do
    not_if 'test -d $HOME/.config'
  end
  execute 'ln -sf $HOME/.dotfiles/config/.config/karabiner/ $HOME/.config/' do
    not_if 'test -d $HOME/.config/karabiner'
  end
else
  raise NotImplementedError
end

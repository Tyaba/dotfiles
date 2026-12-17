case node[:platform]
when 'darwin'
  execute 'brew install --cask visual-studio-code' do
    not_if 'brew list --cask visual-studio-code >/dev/null 2>&1'
  end
else
  raise NotImplementedError
end

case node[:platform]
when 'darwin'
  # Claude Duet updates itself, so install only when the cask is not registered
  # (an upgrade through brew would run against a newer self-updated app).
  execute 'brew install --cask claude-duet' do
    not_if 'brew list --cask claude-duet >/dev/null 2>&1'
  end
else
  raise NotImplementedError
end

#!/bin/bash
# 指定した時間だけ pmset disablesleep を 1 にし、期限が来たら自動で 0 に戻す。
#
# 期限の監視は root の LaunchDaemon が 60 秒ごとに行う。ターミナルを閉じても
# 再起動しても期限は有効で、戻し終えたら LaunchDaemon は自分自身を削除する。
set -euo pipefail

LABEL=com.tyaba.nosleep
PLIST=/Library/LaunchDaemons/$LABEL.plist
PB=/usr/libexec/PlistBuddy

usage() {
  cat <<'USAGE'
Usage:
  nosleep <時間>   指定した時間だけスリープを無効にする (例: nosleep 3, nosleep 0.5)
                   実行中にもう一度呼ぶと、今からの時間で期限を置き換える
  nosleep off      今すぐスリープを有効に戻す
  nosleep          現在の状態と期限を表示する
USAGE
}

render_plist() {
  # root が実行するコマンドは plist に埋め込む (ユーザーが書き換えられるファイルを root に実行させない)
  cat <<PLIST_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>EnvironmentVariables</key>
  <dict><key>DEADLINE</key><string>$1</string></dict>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/sh</string>
    <string>-c</string>
    <string>[ "\$(/bin/date +%s)" -lt "\$DEADLINE" ] || { /usr/bin/pmset -a disablesleep 0 &amp;&amp; /bin/rm -f $PLIST &amp;&amp; /bin/launchctl bootout system/$LABEL; }</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>StartInterval</key><integer>60</integer>
</dict>
</plist>
PLIST_EOF
}

status() {
  local disabled deadline
  disabled=$(pmset -g | awk '$1 == "SleepDisabled" { print $2 }')
  if [ "${disabled:-0}" != 1 ]; then
    echo "スリープ: 有効 (通常の状態)"
  elif [ -f "$PLIST" ]; then
    deadline=$("$PB" -c 'Print :EnvironmentVariables:DEADLINE' "$PLIST")
    echo "スリープ: 無効 ($(date -r "$deadline" '+%m/%d %H:%M') に自動で戻る)"
  else
    echo "スリープ: 無効 (期限なし。nosleep off で戻す)"
  fi
}

unload() {
  sudo launchctl bootout "system/$LABEL" 2>/dev/null || true
}

case "${1:-}" in
  '') status ;;
  -h | --help) usage ;;
  --render) render_plist "$2" ;;
  off)
    sudo -v
    sudo pmset -a disablesleep 0
    unload
    sudo rm -f "$PLIST"
    status
    ;;
  *)
    if ! [[ $1 =~ ^([0-9]+(\.[0-9]+)?|\.[0-9]+)$ ]]; then
      usage >&2
      exit 1
    fi
    seconds=$(awk -v h="$1" 'BEGIN { printf "%d", h * 3600 }')
    if [ "$seconds" -lt 60 ]; then
      echo "1 分以上を指定してください" >&2
      exit 1
    fi
    sudo -v
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    render_plist "$(($(date +%s) + seconds))" >"$tmp"
    unload
    sudo install -o root -g wheel -m 644 "$tmp" "$PLIST"
    # 戻す側の登録に成功してから無効化する
    sudo launchctl bootstrap system "$PLIST"
    sudo pmset -a disablesleep 1
    status
    ;;
esac

#!/bin/bash

echo "定期実行のジョブを設置..."

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
USER="${USER:-$(id -un)}"

# launchd/ の plist を ~/Library/LaunchAgents に置き、launchd に登録する（冪等性を考慮）
# リンクにせず、__HOME__ と __USER__ をこの Mac の値に置き換えた写しを置く。ユーザー名が Mac ごとに違い、plist にはホームのパスを直に書く必要があるため
#   $1: launchd/ の中の plist のファイル名
#   $2: ジョブが動かすコマンド。無ければ設置しない
install_agent() {
  local name="$1"
  local required="$2"
  local label="${name%.plist}"
  local src="$DOTFILES_DIR/launchd/$name"
  local dst="$LAUNCH_AGENTS_DIR/$name"
  local domain
  domain="gui/$(id -u)"

  if [ ! -f "$src" ]; then
    echo "⚠️ launchd/$name が見つかりません。"
    return
  fi
  if [ ! -x "$required" ]; then
    echo "⚠️ $required が無いので、$label は設置しません。Brewfile を入れ直したあとで、もう一度実行してください。"
    return
  fi

  local rendered
  rendered="$(sed -e "s|__HOME__|$HOME|g" -e "s|__USER__|$USER|g" "$src")"

  if [ -f "$dst" ] && [ "$(cat "$dst")" = "$rendered" ] && launchctl print "$domain/$label" > /dev/null 2>&1; then
    echo "$label は既に設置されています。"
    return
  fi

  mkdir -p "$LAUNCH_AGENTS_DIR"
  printf '%s\n' "$rendered" > "$dst"
  # 中身を変えた時は、登録し直さないと launchd が古い中身で動き続ける
  launchctl bootout "$domain/$label" 2> /dev/null || true
  if launchctl bootstrap "$domain" "$dst"; then
    echo "$label を設置しました。"
  else
    echo "⚠️ $label を launchd に登録できませんでした。あとで次を実行してください: launchctl bootstrap $domain $dst"
  fi
}

# 毎週月曜 8:45 に mo clean を流す。消さないものは .config/mole/whitelist に書く
install_agent "local.mole-clean.plist" "/opt/homebrew/bin/mo"

echo "定期実行のジョブを設置しました！"

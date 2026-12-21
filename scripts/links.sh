#!/bin/bash

echo "設定ファイルを設置..."

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# dotfiles の中のファイルやフォルダへ、シンボリックリンクを張る（冪等性を考慮）
#   $1: dotfiles の中のパス
#   $2: リンクを置く場所
link() {
  local src="$DOTFILES_DIR/$1"
  local dst="$2"

  if [ ! -e "$src" ]; then
    echo "⚠️ $1 が見つかりません。"
    return
  fi

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "シンボリックリンクは既に存在します: $dst"
    return
  fi

  # 既にあるファイルやフォルダは、消さずに名前を変えて残す
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup
    backup="$dst.bak-$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$backup"
    echo "既存の $dst を $backup に退避しました。"
  fi

  ln -s "$src" "$dst"
  echo "シンボリックリンクを作成: $dst -> $src"
}

link ".zprofile" "$HOME/.zprofile"
link ".config/mise/config.toml" "$HOME/.config/mise/config.toml"
# Mole の除外の一覧。mo clean --whitelist で直すと、リンクの先のこのファイルが書き換わる
link ".config/mole/whitelist" "$HOME/.config/mole/whitelist"
link "local/bin/git-squashed" "$HOME/local/bin/git-squashed"

# Karabiner-Elements は、ファイル 1 個のリンクでは設定の変更を検知できないので、フォルダごとリンクにする
# https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/
link ".config/karabiner" "$HOME/.config/karabiner"

# Xcode のキーバインドは、Xcode 自身が書き換えるファイルなので、リンクにせずコピーで置く
XCODE_KEYBINDINGS_DIR="$HOME/Library/Developer/Xcode/UserData/KeyBindings"
if [ -f "$DOTFILES_DIR/xcode/KeyBindings/Default.idekeybindings" ]; then
  if [ -f "$XCODE_KEYBINDINGS_DIR/Default.idekeybindings" ]; then
    echo "Xcode のキーバインドは既に存在します。"
  else
    mkdir -p "$XCODE_KEYBINDINGS_DIR"
    cp "$DOTFILES_DIR/xcode/KeyBindings/Default.idekeybindings" "$XCODE_KEYBINDINGS_DIR/"
    echo "Xcode のキーバインドを設置しました。"
  fi
else
  echo "⚠️ Xcode のキーバインドが見つかりません。"
fi

echo "設定ファイルを設置しました！"

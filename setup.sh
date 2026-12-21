#!/bin/bash

set -e

# 各スクリプト (scripts/*.sh) からも参照するので export する
export DOTFILES_DIR="$HOME/dotfiles"

# --- Homebrew のインストール ---
if ! command -v brew &> /dev/null; then
  echo "Homebrew をインストールします..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# --- Homebrew の PATH 設定 (Apple Silicon & Intel 両対応) ---
if [[ "$(uname -m)" == "arm64" ]]; then
  HOMEBREW_PATH="/opt/homebrew/bin/brew"
else
  HOMEBREW_PATH="/usr/local/bin/brew"
fi

# .zprofile は dotfiles のものをリンクするので、ここでは書き足さない (scripts/links.sh)
eval "$("$HOMEBREW_PATH" shellenv)"

# --- dotfiles リポジトリのクローン ---
if [ -d "$DOTFILES_DIR" ]; then
  echo "dotfiles リポジトリが既に存在します。更新を確認します..."
  cd "$DOTFILES_DIR"

  # ローカル変更があるか確認
  if ! git diff --quiet || ! git diff --staged --quiet; then
    echo "ローカルに未コミットの変更があります。変更を一時コミットします..."
    git add .
    git commit -am "Auto-save before pull"
  fi

  # pull して最新状態に更新
  echo "リモートの最新状態を取得します..."
  git pull --rebase origin main || {
    echo "⚠️ git pull に失敗しました。変更を破棄してリセットしたい場合は以下を実行してください:"
    echo "cd $DOTFILES_DIR && git reset --hard origin/main"
    exit 1
  }

  # 変更がある場合はリモートにプッシュ
  if ! git diff --quiet origin/main; then
    echo "ローカルの変更をリモートにプッシュします..."
    git push origin main || {
      echo "⚠️ git push に失敗しました。手動でプッシュしてください。"
      exit 1
    }
  else
    echo "リモートとの差分はありません。"
  fi
else
  echo "dotfiles リポジトリをクローンします..."
  git clone https://github.com/kazumanagano/dotfiles.git "$DOTFILES_DIR"
fi

# --- git-prompt.sh と git-completion.bash の設定 ---
ZSH_DIR="$HOME/.zsh"
mkdir -p "$ZSH_DIR"

if [ ! -f "$ZSH_DIR/git-prompt.sh" ]; then
  echo "git-prompt.sh をダウンロードしています..."
  curl -o "$ZSH_DIR/git-prompt.sh" https://raw.githubusercontent.com/git/git/master/contrib/completion/git-prompt.sh
else
  echo "git-prompt.sh は既に存在しています。"
fi

if [ ! -f "$ZSH_DIR/git-completion.bash" ]; then
  echo "git-completion.bash をダウンロードしています..."
  curl -o "$ZSH_DIR/git-completion.bash" https://raw.githubusercontent.com/git/git/master/contrib/completion/git-completion.bash
else
  echo "git-completion.bash は既に存在しています。"
fi

# --- .finicky.js のシンボリックリンクを作成 ---
if [ -f "$DOTFILES_DIR/.finicky.js" ]; then
  if [ -L "$HOME/.finicky.js" ]; then
    echo ".finicky.js のシンボリックリンクは既に存在します。"
  else
    ln -sf "$DOTFILES_DIR/.finicky.js" "$HOME/.finicky.js"
    echo "シンボリックリンクを作成: $HOME/.finicky.js -> $DOTFILES_DIR/.finicky.js"
  fi
else
  echo "⚠️ .finicky.js が見つかりません。"
fi

# 各スクリプトを実行
# Brewfile の項目が 1 つでも入らないと、brew bundle は失敗で終わる。そこで止めずに、残りの設定へ進む
bash "$DOTFILES_DIR/scripts/homebrew.sh" || echo "⚠️ Brewfile の一部を入れられませんでした。原因を直したあと、brew bundle --file=\"$DOTFILES_DIR/Brewfile\" をやり直してください。"

# --- Claude Code の CLI ---
# Homebrew の cask は自動で更新されないので、Brewfile には入れず、公式のインストーラー (~/.local/bin/claude、自動更新) で入れる。
# ~/.local/bin は .zshrc で PATH に入れているので、インストーラーが出す PATH の案内には従わない (.zshrc は公開リポジトリへのリンク)
if [ -x "$HOME/.local/bin/claude" ]; then
  echo "Claude Code は既に入っています: $("$HOME/.local/bin/claude" --version 2>/dev/null)"
else
  echo "Claude Code を公式のインストーラーで入れます..."
  # pipefail が無いと、curl が失敗しても空の入力で bash が成功で終わり、警告が出ない
  ( set -o pipefail; curl -fsSL https://claude.ai/install.sh | bash ) || echo "⚠️ Claude Code を入れられませんでした。あとで curl -fsSL https://claude.ai/install.sh | bash を実行してください。"
fi

# --- Devin CLI ---
# 公式のインストールスクリプトで ~/.local/bin/devin に入れる (Homebrew の cask は brew upgrade での更新になる)。
# スクリプトは最後に対話式の devin setup (ログイン) を起動する。curl | bash だと標準入力がパイプのままで
# setup が入力を受け取れないので、いったんファイルに落としてから実行する
if [ -x "$HOME/.local/bin/devin" ]; then
  echo "Devin CLI は既に入っています: $("$HOME/.local/bin/devin" --version 2>/dev/null)"
else
  echo "Devin CLI を公式のインストールスクリプトで入れます。最後にログインを求められます..."
  DEVIN_INSTALLER="$(mktemp "${TMPDIR:-/tmp}/devin-install.XXXXXX")"
  { curl -fsSL https://cli.devin.ai/install.sh -o "$DEVIN_INSTALLER" && bash "$DEVIN_INSTALLER"; } || echo "⚠️ Devin CLI を入れられませんでした。あとで curl -fsSL https://cli.devin.ai/install.sh | bash を実行してください。"
  rm -f "$DEVIN_INSTALLER"
fi

bash "$DOTFILES_DIR/scripts/links.sh"
bash "$DOTFILES_DIR/scripts/macos.sh"
bash "$DOTFILES_DIR/scripts/git.sh"
bash "$DOTFILES_DIR/scripts/zsh.sh"
bash "$DOTFILES_DIR/scripts/xcode.sh"
bash "$DOTFILES_DIR/scripts/launchd.sh"

# --- dotfiles のリモートを SSH にする ---
# clone は鍵が無くても通る HTTPS で行い、scripts/git.sh で GitHub にログインして SSH の鍵を登録したあとで切り替える。
# 鍵で GitHub に入れない時 (ログインに失敗した時など) は切り替えない。切り替えると、次の setup.sh の pull が失敗するため
DOTFILES_SSH_URL="git@github.com:kazumanagano/dotfiles.git"
if [ "$(git -C "$DOTFILES_DIR" remote get-url origin)" != "$DOTFILES_SSH_URL" ]; then
  if ssh -T -o BatchMode=yes -o StrictHostKeyChecking=accept-new git@github.com 2>&1 | grep -q "successfully authenticated"; then
    git -C "$DOTFILES_DIR" remote set-url origin "$DOTFILES_SSH_URL"
    echo "dotfiles のリモートを SSH にしました: $DOTFILES_SSH_URL"
  else
    echo "⚠️ SSH の鍵で GitHub に入れないので、dotfiles のリモートは HTTPS のままにしました。"
    echo "  gh auth login のあとで、次を実行してください: git -C \"$DOTFILES_DIR\" remote set-url origin $DOTFILES_SSH_URL"
  fi
fi

echo "セットアップが完了しました！ 🚀"
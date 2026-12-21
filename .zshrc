# =======================
# Homebrew (静的展開 — brew shellenv + path_helper の ~260ms を削減)
# `brew shellenv` の出力が変わったら再生成: /opt/homebrew/bin/brew shellenv
# =======================
export HOMEBREW_PREFIX="/opt/homebrew"
export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
export HOMEBREW_REPOSITORY="/opt/homebrew"
fpath=("/opt/homebrew/share/zsh/site-functions" $fpath)
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
[ -z "${MANPATH-}" ] || export MANPATH=":${MANPATH#:}"
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

# PATH の重複エントリを自動排除 (zprofile との二重登録対策)
typeset -U path PATH

# =======================
# PATH 設定
# =======================
export PATH="$HOME/local/bin:$PATH"
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
export PATH="${AQUA_ROOT_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/aquaproj-aqua}/bin:$PATH"

# =======================
# mise (shims 静的展開 — activate の eval コストを回避)
# =======================
export PATH="$HOME/.local/share/mise/shims:$PATH"

# =======================
# Git のプロンプト設定
# =======================

# git-prompt の読み込み
if [ -f ~/.zsh/git-prompt.sh ]; then
  source ~/.zsh/git-prompt.sh
else
  echo "git-prompt.sh が ~/.zsh ディレクトリに見つかりません。"
fi

# git-completion の読み込み
if [ -f ~/.zsh/git-completion.bash ]; then
  zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.bash
else
  echo "git-completion.bash が ~/.zsh ディレクトリに見つかりません。"
fi

# =======================
# Git プロンプト表示設定
# =======================
setopt PROMPT_SUBST
GIT_PS1_SHOWDIRTYSTATE=true
# ↓ untracked スキャンは巨大 monorepo だと Enter のたびに数百ms かかる (Defender が更に増幅) ため無効化。
#   特定リポジトリだけ有効にしたい場合: git config bash.showUntrackedFiles true
GIT_PS1_SHOWUNTRACKEDFILES=false
GIT_PS1_SHOWSTASHSTATE=true
GIT_PS1_SHOWUPSTREAM=auto

export PROMPT="%F{green}${USER}:%f%F{blue}%(5~|%-1~/…/%3~|%4~)%f%F{red}\$(__git_ps1)%f
%F{yellow}%(!.#.$) %F{white}"

# =======================
# 補完機能の設定
# =======================
fpath=(~/.zsh $fpath)

# 大文字小文字を区別しない補完
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# compinit（1日1回だけ再生成、それ以外はキャッシュ）
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# `=` 記号を使った変数代入の補完
setopt magic_equal_subst

# =======================
# 履歴設定
# =======================
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt inc_append_history
setopt share_history
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt hist_ignore_space

# =======================
# プラグインの有効化
# =======================
if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
    source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
    source "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# =======================
# git script
# =======================
# (PATH は上部で一括設定済み)

# GPG ($TTY は zsh 組み込み変数 — `tty` コマンドの fork を削減)
export GPG_TTY=$TTY

# 1Password CLI — daemon がセッション管理を妨げるため無効化
export OP_DAEMON_ENABLED=0

# Google Cloud SDK (Homebrew)
if [ -f '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc' ]; then . '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc'; fi
if [ -f '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc' ]; then . '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc'; fi

# ~/.local/bin を PATH に追加（元: $HOME/.local/bin/env）
case ":${PATH}:" in
    *:"$HOME/.local/bin":*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"

# =======================
# claude code
# =======================

# export ANTHROPIC_DEFAULT_OPUS_MODEL="claude-fable-5[1m]"
# export ANTHROPIC_DEFAULT_SONNET_MODEL="claude-sonnet-5[1m]"
# export ANTHROPIC_MODEL="opusplan"

# direnv（kauche-app の .envrc を cd 時に読む）
eval "$(direnv hook zsh)"

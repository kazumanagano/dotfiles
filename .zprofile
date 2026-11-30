# Homebrew — 静的展開 (.zshrc と同じ理由で eval "$(brew shellenv)" の ~100-200ms を削減)
# .zshrc 側で HOMEBREW_* / MANPATH / INFOPATH は設定済み。ここは非対話ログインシェル用の PATH のみ。
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

# XCODE_PATH は未使用 (export もされていない) だったため削除。
# 毎ログインシェルで xcode-select プロセスを fork していた。必要なら復活:
# XCODE_PATH=$(xcode-select --print-path)

alias unlock="echo 'test' | gpg --clearsign"

# dotfiles

macOS（Apple シリコン）の開発環境を作り直すための設定。

## 使い方

まっさらな Mac のターミナルで実行する。何度実行してもよい。

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kazumanagano/dotfiles/main/setup.sh)"
```

`setup.sh` は次の順に進む。

1. Homebrew を入れる。
2. このリポジトリを `~/dotfiles` に clone する。既にあれば pull する。この時、未コミットの変更があれば、自動でコミットして push する。
3. `Brewfile` のアプリとコマンドを入れる（`scripts/homebrew.sh`）。入らないものがあっても、止まらずに先へ進む。
4. Claude Code の CLI を、公式のインストーラーで `~/.local/bin/claude` に入れる（自動で更新される）。既に入っていれば何もしない。Homebrew の cask は自動で更新されないので、`Brewfile` には入れていない。
5. Devin CLI を、公式のインストールスクリプトで `~/.local/bin/devin` に入れる。既に入っていれば何もしない。入れたあと、ログイン（`devin setup`）を求められる。
6. 設定ファイルを置く（`scripts/links.sh`）。
7. macOS の設定を書き込む（`scripts/macos.sh`）。
8. git の設定と、コミットの署名の鍵を用意する（`scripts/git.sh`）。途中で GitHub へのログインと、鍵を作るかどうかを聞かれる。
9. zsh のプラグインを入れ、`.zshrc` をリンクする（`scripts/zsh.sh`）。
10. Xcode の設定を書き込む（`scripts/xcode.sh`）。
11. 定期実行のジョブを launchd に登録する（`scripts/launchd.sh`）。いまは、毎週月曜 8:45 に `mo clean` を流すジョブだけ。
12. dotfiles のリモートを SSH（`git@github.com:kazumanagano/dotfiles.git`）に替える。8 で登録した鍵で GitHub に入れない時は、HTTPS のままにする。

終わったら、新しいターミナルを開く。

## 入っているもの

| ファイル | 置き場所 | 置き方 |
|---|---|---|
| `.zshrc` | `~/.zshrc` | リンク |
| `.zprofile` | `~/.zprofile` | リンク |
| `.finicky.js` | `~/.finicky.js` | リンク |
| `.gitignore_global` | `~/.config/git/ignore` | リンク |
| `.config/mise/config.toml` | `~/.config/mise/config.toml` | リンク |
| `.config/mole/whitelist` | `~/.config/mole/whitelist` | リンク |
| `.config/karabiner/` | `~/.config/karabiner/` | フォルダごとリンク |
| `local/bin/git-squashed` | `~/local/bin/git-squashed` | リンク |
| `xcode/KeyBindings/Default.idekeybindings` | `~/Library/Developer/Xcode/UserData/KeyBindings/` | コピー |
| `launchd/local.mole-clean.plist` | `~/Library/LaunchAgents/` | ホームのパスとユーザー名を埋めてコピー |
| `Brewfile` | — | `brew bundle` で入れる |

置く場所に既にファイルがある時の動きは、置くスクリプトによって違う。

- `scripts/links.sh` が置くもの（`.zprofile`、mise、Mole の除外、Karabiner、`git-squashed`）: 消さずに `.bak-日時` を付けて残す。
- `.zshrc`、`.finicky.js`、`~/.config/git/ignore`: リンクでないファイルがあると、上書きする。
- Xcode のキーバインド: 既にあれば、置かない。
- launchd の plist: 中身が違えば上書きし、launchd に登録し直す。

## 入れないもの

このリポジトリは公開している。`setup.sh` は、`~/dotfiles` の未コミットの変更を自動でコミットして push するので、置いたものはそのまま公開される。

- 秘密の鍵、トークン
- 勤務先ごとの設定

## Brewfile を今の状態に合わせる

```sh
brew bundle dump --file="$HOME/dotfiles/Brewfile" --force
```

書き出したあと、この Mac にしか無い tap や、勤務先向けのものが混じっていないかを見てから commit する。

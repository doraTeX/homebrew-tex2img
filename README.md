# homebrew-tex2img

macOS版[TeX2img](https://tex2img.tech/)のCLIをインストールするHomebrew Formulaです。

## インストール

```sh
brew tap doratex/tex2img
brew install doratex/tex2img/tex2img
```

GUIアプリはインストールしません。CLIの配布済みUniversal Binaryを使用します。

## 依存関係

次の周辺ツールはHomebrewでインストールします。

| Formula | 使用するコマンド |
| --- | --- |
| `ghostscript` | `gs` |
| `poppler` | `pdftops` |
| `mupdf-tools` | `mudraw` |

TeX Liveは依存関係に含めません。MacTeX等のTeX環境を別途用意し、その実行ファイルのディレクトリをPATHに追加してください。MacTeXの場合は次の設定です。

```sh
export PATH="/Library/TeX/texbin:$PATH"
```

デフォルトのLaTeXコンパイラは`pdflatex`です。ほかに`epstopdf`が必要で、DVIを出力するコンパイラを使うときは`dvipdfmx`も必要です。別のコンパイラは、`--latex`オプション、原稿の先頭の指示行（`% LaTeX compiler: uplatex`など）、環境変数`TEX2IMG_LATEX`（DVIドライバは`TEX2IMG_DVIDRIVER`）で選べます。優先順は「`--latex` ＞ 指示行 ＞ 環境変数 ＞ デフォルト」です。

これまでのデフォルト（`platex`）でコンパイルしたいときは、シェルの設定ファイルに次の行を加えてください（`--latex`も有効な指示行もない原稿に効きます。指示行より優先させたいときは`--latex platex`を指定してください）。

```sh
export TEX2IMG_LATEX=platex
```

詳しくは`tex2img --help`と[TeX2imgのWebサイト](https://tex2img.tech/)を参照してください。

このリポジトリのFormulaは、wtsnjp氏の[homebrew-tex2img](https://github.com/wtsnjp/homebrew-tex2img)を基にしています。Formulaのライセンスは[Public Domain](LICENSE)、配布するTeX2img本体のライセンスはGPL-2.0-or-laterです。

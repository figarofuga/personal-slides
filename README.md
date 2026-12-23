# personal-slides

医学・統計学の学習ノートをQuartoでまとめた個人サイトです。

公開サイト：[personal-slides](https://figarofuga.github.io/personal-slides/)

## 環境の管理

Linux x86_64 で、Pixi が Python、Quarto、Deno、CmdStan、Jupyter、arf と
CmdStan 用のコンパイラを管理します。rig 0.12.1 が R 4.5.3 とプロジェクト専用の
R パッケージを管理します。

- Pixi の依存関係は `pixi.toml` と `pixi.lock` に記録します。
- R の依存関係は `rproj.toml` と `rproj.lock` に記録します。
  `.Renviron` と `.rvenvlib/` は rig が生成する起動用ファイルです。
- `.pixi/` と `.rvenv/` は各マシンで生成します。R 本体はユーザー領域に置き、
  `.rvenv/lib` は `~/.local/share/rig/project-libraries/` 内の専用ライブラリを参照します。
  プロジェクトを移動した場合は新しい場所で復元してください。

## セットアップ

Windows では WSL2 内に clone し、VS Code で **Dev Containers: Reopen in Container**
を実行します。自動セットアップで `Pixi base ready.` が表示されたら、
コンテナ内のターミナルで次を実行します。
[Docker Desktop と Codespaces の準備](.devcontainer/README.md)

```bash
bash .devcontainer/setup.sh --check
```

WSL2・Linux で直接使う場合は Pixi 0.81〜0.84、curl、Git、GNU make、GCC・G++、
gfortran、ja_JP.UTF-8 と日本語フォントを用意し、リポジトリ直下で実行します。
Ubuntu での OS パッケージは [Dockerfile](.devcontainer/Dockerfile) を参照してください。

```bash
env -u PIXI_NO_INSTALL -u PIXI_FROZEN pixi install --locked
pixi run --as-is restore
pixi run --as-is check
```

`restore` は配布物の SHA-256 を確認してプロジェクト用の rig を `.pixi/rig/bin` に置き、
R をユーザーモードで追加してロック済みのパッケージを同期し、IRkernel を Pixi に登録します。
初回は Stan 関連の C++ コンパイルに時間がかかります。中断した場合も同じ手順で再開できます。
環境定義の変更を取り込んだ後は復元を再実行し、R セッションと Quarto プレビューを再起動します。
direnv を使う場合は `direnv reload` も実行します。

## 日常の操作

```bash
pixi run --as-is R
pixi run --as-is preview
pixi run --as-is quarto render statistics/visualization/index.qmd --no-clean
pixi run --as-is render-site
```

WSL2 と Dev Container で同じ作業ディレクトリを使う場合は、それぞれで初回復元を行います。
VS Code の **R: Create R terminal** は arf を使います。Positron と VS Code の
バックグラウンド処理は `.rvenv/bin/R` を使います。Jupyter では **R (Pixi + rig)** を選びます。
`.Rprofile` はエディターから直接起動した R にも Pixi の Python と CmdStan を指定します。
Quarto の knitr は `QUARTO_R` で指定した `.rvenv/bin/Rscript` を使用します。

## パッケージの取得元

通常の R パッケージには P3M の manylinux バイナリを優先し、必要なものをソースから構築します。
`cmdstanr`、`sess`、`stanli` は Git commit を固定しています。
`httpgd 2.1.4` は既存の `systemfonts 1.3.2` と組み合わせるためソースから構築します。
`ggplot2 4.0.4` も、`S7 0.2.2` で連続値の凡例を描画できるようソースから構築します。
`rstan 2.39.1` と `rstanarm 2.32.2` は同じ StanHeaders・RcppParallel を使ってビルドします。
`rmsb` は configure で `rstantools` を使うため、初回は通常の依存関係の同期後に
dev グループで導入します。ビルド時は `scripts/Makevars` と `MAKEFLAGS=-j1` で
メモリ使用量を抑えます。renv パッケージは他のパッケージの依存関係として含まれます。

## 環境の更新

`rproj.toml` の対象パッケージのバージョンを編集し、次の手順でロックを更新します。
R 本体を変更するときは `R` と `r-versions` の両方を更新します。

```bash
pixi run --as-is rig proj lock
pixi run --as-is restore
pixi run --as-is check
```

新規追加や削除には `pixi run --as-is rig proj add --no-sync パッケージ名`、
`pixi run --as-is rig proj remove --no-sync パッケージ名` も使えます。
追加後は `rproj.toml` の版指定と `rproj.lock` の取得元を確認してください。
Python とツールの追加には `pixi add` を使います。変更した定義とロックは一緒に保存します。
[rig プロジェクト管理](https://rig.r-lib.org/reference/proj.html)

`check` ではロックとの一致、ライブラリの参照先、Python 連携、CmdStan・RStan のコンパイル、
rstanarm・rmsb を含む短いサンプリング、R と Python が混在する Quarto 文書の実行を確認します。
サンプリングは動作確認用の 1 チェーンで、推定結果の収束は判定しません。
教材を確認するときは対象の QMD を個別に render します。
[機械学習教材の計算済みデータの準備](statistics/mlcausal/README.md)

## 変更の保存・サイト公開

パッケージ変更時には、変更された環境定義と必要なソースを一緒にcommitします。

```bash
git add pixi.toml pixi.lock rproj.toml rproj.lock .Renviron .rvenvlib/ .Rprofile scripts/ .devcontainer/
git commit -m "Update analysis environment"
```

記事を変更した場合はサイトを生成し、`docs/`を含めて保存・送信します。

`Ctrl+Shift+B`を押すとrender出来ます。

```bash
pixi run --as-is quarto render medicine/amyloidosis/index.qmd --use-freezer --no-clean
pixi run --as-is preview --port 4200

pixi run --as-is render-site
git add .
git commit -m "progress Time varying cox slides"
git push
```

## よく使う手法

[**酸塩基平衡**]{style="color: red;font-size: 1.2em;"}

## 負荷試験

::: {.panel-tabset}

### Mixed-meal testのやり方

1. 食事前に採血をする

### 絶食試験のやり方 

1. AM 8時に絶食開始

:::

```{r}
if (!exists("ojs_define", mode = "function")) {
  ojs_define <- function(...) invisible(NULL)
}

df2svg <- function(df, file = "table.svg",
                   nrow = 5, ncol = 5,
                   fontsize = 12, padding = 2) {

  # tibbleに変換し、表示範囲を制限
  df <- tibble::as_tibble(df)

  df <- df[
    seq_len(min(nrow, base::nrow(df))),
    seq_len(min(ncol, base::ncol(df)))
  ]

  # 表のデザイン
  theme <- gridExtra::ttheme_minimal(
    base_size = fontsize,
    padding = grid::unit(c(4, 6), "mm"),
    core = list(
      bg_params = list(fill = c("white", "#F2F2F2"), col = NA)
    ),
    colhead = list(
      fg_params = list(fontface = "bold"),
      bg_params = list(fill = "#E0E0E0", col = NA)
    )
  )

  # 表の描画オブジェクト
  g <- gridExtra::tableGrob(
    df, rows = NULL, theme = theme
  )

  # 一時的なSVGデバイスでサイズを計算
  tmp <- tempfile(fileext = ".svg")
  svglite::svglite(tmp)

  width <- grid::convertWidth(
    sum(g$widths) + grid::unit(2 * padding, "mm"),
    "in", valueOnly = TRUE
  )

  height <- grid::convertHeight(
    sum(g$heights) + grid::unit(2 * padding, "mm"),
    "in", valueOnly = TRUE
  )

  grDevices::dev.off()
  unlink(tmp)

  # SVG出力
  svglite::svglite(file, width = width, height = height)
  on.exit(grDevices::dev.off(), add = TRUE)

  grid::grid.newpage()
  grid::grid.draw(g)

  invisible(file)
}

```

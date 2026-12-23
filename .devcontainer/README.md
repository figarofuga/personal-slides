# Docker Desktop・Codespacesでの開発

ローカルではDocker DesktopのWSL2バックエンドでDev Containerを使います。
GitHub Codespacesでも同じDockerfile・Pixi・rigの環境定義を使い、
iPadや他のPCからブラウザで開発できます。
R・Python・Quarto・CmdStan・コンパイラはコンテナ内で復元します。

## 新しいWindows PCでの準備

Windows x64、WSL2のLinuxディストリビューション（例：Ubuntu）、Git、Docker Desktop、
Windows版VS Code、WSL拡張、Dev Containers拡張を用意します。

1. Docker Desktopを起動し、**Use WSL 2 based engine**を有効にします。
   既定で有効になっている環境では、この項目は表示されない場合があります。
2. **Settings → Resources → WSL Integration**で使うディストリビューションを有効にします。
3. WSLのターミナルで`docker version`を実行し、ClientとServerの情報が出ることを確認します。

詳細は[Docker DesktopのWSL2バックエンド](https://docs.docker.com/desktop/features/wsl/)を参照してください。

VS Codeの **Preferences: Open User Settings (JSON)** で、
既存の`dev.containers.dockerPath`がある場合は、その値を`docker`に戻します。
既存のほかの設定は残してください。

```json
{
  "dev.containers.dockerPath": "docker"
}
```

これはVS Codeのユーザー設定で、Gitでは配布されません。
新しいPCでも、明示的に設定している場合は値を確認してください。

WSLのLinuxファイルシステム内（`/home/<user>/`以下）でリポジトリを取得します。

```bash
mkdir -p ~/analysis
cd ~/analysis
git clone https://github.com/figarofuga/personal-slides.git
cd personal-slides
code .
```

コマンドパレットから **Dev Containers: Reopen in Container** を実行します。
Dockerfileのビルド後、`pixi install --locked`が自動実行されます。
エディターはPixiの復元完了前に開くため、コンテナ内のターミナルで進捗を確認してください。

```bash
tail -f .devcontainer/setup.log
```

`Pixi base ready.`が出たら`Ctrl+C`でログ表示を終了し、Rパッケージを復元します。

```bash
bash .devcontainer/setup.sh
```

`Setup completed.`まで確認してからRやQuartoを使います。
初回はダウンロードとソースビルドが必要なため、時間がかかります。
Gitで配布されるのは環境定義であり、インストール済みの環境ではありません。

## 既存のPCで環境定義を更新する

自分の作業をcommitなどで保存してから、リポジトリ直下で更新します。

```bash
git pull --ff-only
```

Dockerfileや`devcontainer.json`が変わった場合は、
**Dev Containers: Rebuild Container**でコンテナを再構築します。
コンテナ外から再構築する場合は **Dev Containers: Rebuild and Reopen in Container** を使います。
Pixiの初期化が終わってから、コンテナ内で次を実行してください。

```bash
bash .devcontainer/setup.sh
```

復元後は起動中のRを再起動します。direnvを使っている場合は`direnv reload`も実行します。
`pixi.toml`・`pixi.lock`・`rproj.toml`・`rproj.lock`・`.Rprofile`・`.Renviron`・`.rvenvlib/`・`scripts/`・
`.devcontainer/`を同じGitリビジョンで取得してください。

## 以前の構成からDocker Desktopへ切り替える場合

VS Codeのユーザー設定を上記の`docker`に戻し、WSL側でプロジェクトを開き直して、
**Dev Containers: Rebuild and Reopen in Container** を実行します。
コンテナ定義はDockerの`--platform=linux/amd64`を使い、Linux x86_64環境を作ります。
UID/GIDはDev Containersの標準の自動調整を使います。

Docker Desktopのイメージ・ボリュームは、以前のコンテナ実行基盤とは別に管理されます。
Docker側に既存の環境ボリュームがなければ、上記の初回復元を行ってください。

## GitHub Codespaces・iPad

使用する環境定義をcommit・pushした後、GitHubの
**Code → Codespaces → Create codespace** から対象ブランチのCodespaceを作成します。
`devcontainer.json`の`hostRequirements`は、最低4コア・メモリ16 GB・ストレージ32 GBです。
作成画面では、この条件を満たすマシンを選びます。
実際の復元には空き容量64 GBを目安にしてください。

ローカルと同じく、初期化ログの`Pixi base ready.`を確認してから、
Codespace内のターミナルでRパッケージを復元します。

```bash
bash .devcontainer/setup.sh
```

iPadや他のPCからは、そのCodespaceをブラウザで開きます。
ビルドと計算はGitHub側で実行されるため、アクセスする端末にDocker Desktopは不要です。
環境定義を更新した既存のCodespaceでは **Codespaces: Rebuild Container** を実行し、
Pixiの初期化後にセットアップを再実行します。

設定の詳細：[Codespacesの最低マシンスペック](https://docs.github.com/en/codespaces/setting-up-your-project-for-codespaces/configuring-dev-containers/setting-a-minimum-specification-for-codespace-machines)、
[Codespaceの再構築](https://docs.github.com/en/codespaces/developing-in-a-codespace/rebuilding-the-container-in-a-codespace)。

## キャッシュ・リソース・復元時の確認

`.pixi`は`${localWorkspaceFolderBasename}-pixi`という名前のボリュームに保存します。
ローカルではフォルダー名が`pixi-test`なら`pixi-test-pixi`です。
ボリュームを残した通常の再構築では、Pixi環境・rig管理のR本体とプロジェクトライブラリを再利用します。
新しいPCや新しいCodespaceには、そのキャッシュがない前提で復元してください。
同じ名前のフォルダーを同じDocker環境で複数使うとボリューム名が重なるため、
異なる環境を並行して使う場合はフォルダー名も分けます。
CodespacesのFull Rebuildなどでボリュームが失われた場合も、環境の再インストールが必要です。

リソースの目安は4コア・メモリ16 GB・空き容量64 GBです。
ローカルではDocker DesktopとWSL2側で利用可能なリソースを確保します。
`hostRequirements`だけでDockerに割り当てるCPUやメモリが増えるわけではありません。
対応環境は`linux-64`です。Apple Siliconではamd64のエミュレーションを使います。

コンテナ内ではホストとは別の `.rvenv` と `~/.local/share/rig` をボリュームに保存します。
Rのバージョンとパッケージの取得元は[ルートREADME](../README.md#パッケージの取得元)を参照してください。

統合検証を単独で実行する場合は次のコマンドを使用します。

```bash
pixi run --as-is check
```

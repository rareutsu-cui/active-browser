# 構築・公開手順

## 基準
Hugo v0.154.5、テーマなしの独自テンプレート、外部フォント・JavaScriptなし。サイトは静的HTMLとCSSで配布する。

## ローカル
既存の `ghcr.io/gohugoio/hugo:v0.154.5` を使う。イメージの確認：

```bash
sudo docker image inspect ghcr.io/gohugoio/hugo:v0.154.5 --format '{{.Id}}'
```

プレビュー（下書き含む）：

```bash
bash scripts/preview.sh
```

プレビューURLは http://127.0.0.1:1314/ 。既存のHugoサイトの1313番とは分離する。

ビルド確認（下書き除外、通信なし）：

```bash
bash scripts/build.sh
```

## Cloudflare Pages — Direct Upload

このリポジトリはSHA-256形式であるため、Cloudflare PagesのGit連携ではなくDirect Uploadを利用する。GitHubの履歴やリポジトリは変更しない。

初回公開の目標は2027年1月1日。作者確認まで記事の `draft: true` を維持する。

1. GitHub ActionsのHugo build checkが合格したことを確認する。
2. 該当実行のArtifactsから `active-browser-public` を取得する（下書きは含まない）。
3. CloudflareのWorkers & PagesでPagesのDirect Uploadを選ぶ。
4. プロジェクト名を `active-browser` として、ZIPまたは展開した成果物をアップロードする。
5. 発行されたURLを確認する。2026年12月31日に `https://active-browser.pages.dev/` で初回デプロイ成功。baseURLは確定済み。

更新は同じPagesプロジェクトの新規デプロイとして行う。

### 自動デプロイ（GitHub Actions + Wrangler）

自動デプロイは初期状態では無効。設定後、mainブランチのビルド・検証成功時に、本番用成果物だけを既存のPagesプロジェクトへ配備する。PRや下書きプレビューを配備しない。

1. CloudflareでカスタムAPIトークンを作成する。権限は Account / Cloudflare Pages / Edit、対象は使用中の1アカウントのみ。不要な権限を付与しない。
2. GitHubリポジトリの Settings > Secrets and variables > Actions > Secrets に `CLOUDFLARE_API_TOKEN` と `CLOUDFLARE_ACCOUNT_ID` を登録する。トークンはチャット・コミット・ログに貼らない。
3. 同じActions設定の Variables に `CF_AUTO_DEPLOY` を作成し、値を `true` にする。設定するまではビルドとZIP生成のみ。
4. ActionsのHugo build checkをmainで手動実行し、Deploy to Cloudflare Pagesジョブが成功するか確認する。以後、main更新で自動配備する。

停止は変数を `false` に変更する。必要ならCloudflareのAPIトークンを失効する。手動のDirect Uploadも引き続き利用できる。記事の公開可否は `draft` により作者が管理する。認証情報はリポジトリの本文に保存しない。

OBSOSの配布ファイルはこのサイトへコピーせず、GitHub Releases等へのリンクで扱う。

参考：
- https://developers.cloudflare.com/pages/get-started/direct-upload/
- https://developers.cloudflare.com/pages/platform/known-issues/

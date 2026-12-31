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

更新は同じPagesプロジェクトの新規デプロイとして行う。今後必要に応じてGitHub ActionsとWranglerによる自動デプロイを検討する。認証情報はリポジトリに保存しない。

OBSOSの配布ファイルはこのサイトへコピーせず、GitHub Releases等へのリンクで扱う。

参考：
- https://developers.cloudflare.com/pages/get-started/direct-upload/
- https://developers.cloudflare.com/pages/platform/known-issues/

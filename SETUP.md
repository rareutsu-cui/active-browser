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

ビルド確認（下書き除外、通信なし）：

```bash
bash scripts/build.sh
```

## Cloudflare Pages

GitHub の `rareutsu-cui/active-browser` を接続する。

| 設定 | 値 |
|---|---|
| Production branch | main |
| Framework preset | Hugo |
| Build command | `hugo --minify -b "$CF_PAGES_URL"` |
| Build output directory | public |
| Root directory | リポジトリ直下 |
| Environment variable | HUGO_VERSION=0.154.5 |

本番URL確定後に hugo.toml の baseURL を更新する。プレビュー環境にも同じ Hugo バージョンを設定する。

OBSOSの配布ファイルはこのサイトへコピーせず、GitHub Releases等へのリンクで扱う。

参考: https://developers.cloudflare.com/pages/framework-guides/deploy-a-hugo-site/

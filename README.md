# Active Browser

ブラウザの開発・実機検証・省資源化の研究記録。

特定のブラウザやエンジンの広報に従属せず、実際に動かして分かったことを記録する独立した技術サイト。

- 記事：Markdown / Hugo v0.154.5
- 検証：既存の Hugo Docker イメージ
- 履歴：GitHub
- 公開：[Cloudflare Pages](https://active-browser.pages.dev/)（Direct Upload、記事初回公開予定：2027-01-01）

## 管理資料
- [Admin.md](Admin.md) — 運営方針
- [CONCEPT.md](CONCEPT.md) — サイトの概念
- [SETUP.md](SETUP.md) — 構築・公開手順
- [STATUS.md](STATUS.md) — 進行状況
- [AGENTS.md](AGENTS.md) — AIによる作業の指針

## 記事を書く

`content/posts/記事名.md` に Markdown を置く。下書きは `draft: true` とし、本文を確認してから `false` に変更する。

> 公開リポジトリなので、下書きもGitHub上から読める。非公開情報や個人情報はコミットしない。

### 記事の種類

| 種類 | 役割 | Hugo archetype |
|---|---|---|
| ブラウザ紹介 | 開発理念・設計・公式情報・現状 | browser |
| 検証・開発記録 | 版ごとの状況、測定、問題、改善 | lab |
| 着想・考察 | 発見、思いつき、他の開発への応用 | idea |

記事は日付と版を残し、同じ対象の紹介・更新記録をリンクする。詳しくは CONCEPT.md と Admin.md を参照。

## ローカル確認

```bash
bash scripts/preview.sh
```

ブラウザで http://127.0.0.1:1314/ を開く。Ctrl+C で終了する。

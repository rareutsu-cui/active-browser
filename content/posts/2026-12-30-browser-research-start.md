---
title: "2026年12月末、ブラウザの軽さと実用性を考える"
date: 2026-12-30T00:00:00+09:00
draft: true
description: "中古のLet's note SZ6を使ったブラウザの実機検証から、Active Browserの研究を始める。"
categories: ["着想・考察"]
tags: ["省資源化", "Servo", "OBSOS", "Assemblium", "AI-Browser", "Linux"]
---

ブラウザを選ぶとき、私は軽さだけで判断するつもりはない。一番リソースを食う作業を、選んだブラウザで無理なく行えるか。今の私なら、複数のAIを利用しながら執筆やソフトウェアの開発を進める環境がそれにあたる。

一方、調べ物や記事の閲覧なら、もっと小規模なブラウザでも用が足りるかもしれない。そこで、いつも使うブラウザとは別に、独自エンジンを持つブラウザを実際に動かしてみることにした。

## 検証機材

- Panasonic Let's note CF-SZ6
- Intel Core i5-7300U（2コア・4スレッド）
- メモリ8GB
- Ubuntu 26.04系 / Cinnamon
- Windows向けOBSOSはDocker＋Wine 10.0、Servo・AssembliumはLinuxネイティブ版

新品の高性能機ではない。普段の執筆にも使っているこの中古PCで、どこまで実用になるかを見ていきたい。

## それぞれが目指すもの

### Servo 0.9.0

Servoは、アプリケーションにWeb技術を組み込むための軽量・高性能なエンジンを目指すプロジェクトだ。Linux版のservoshellを動かし、自分のHugoサイトで日本語本文と画像が表示されることを確認した。

公式の2026年12月11日付の[0.9.0リリース記事](https://servo.org/blog/2026/12/11/servo-0.9.0-release/)では、同一のノートPCでSpeedometer 3.1の得点が0.6.0の7.66から11.84へ上昇し、平均メモリ使用量が2,833MBから1,063MBへ減ったと報告されている。これは開発元による測定であり、私のSZ6での数値ではない。

実際に使ってみると、日本語ページの閲覧はできた一方、記事を更新して再読み込みしても変更がすぐ反映されない場面があった。外部スクリプトへの接続エラーや、コメント関連のJavaScriptエラーも出ている。原因をすべてServoに帰することはできないが、現時点ではWeb制作やAI常駐の主力として使うには課題が残る。

### OBSOS日本語版 001.7

OBSOSの[原作者による紹介](https://github.com/servo/servo/discussions/50749)では、自作OSに組み込むブラウザを求めてServoを採用した経緯と、同期先を利用者が選べる仕組みが説明されている。

私が検証しているのは、そのOBSOSを日本語環境へ向けて改修している[非公式の日本語版](https://github.com/rareutsu-cui/OBSOS)だ。Windows向けのバイナリをDocker内のWineで動かすところから始めた。

初期の試験ではGPU描画の初期化、本物のIMEとの受け渡し、待機中のCPU負荷などが問題になった。001.6では負荷が大きく低下した。001.7ではWineの仮想デスクトップ上で日本語の歓迎画面が表示され、CPU描画で動作することを確認した。今回の起動ではWebGLは利用できない。001.7のGPU動作や長時間の安定性は引き続き確認が必要になる。

### Assemblium 0.10.1

[Assemblium](https://github.com/abedelez/assemblium)は、x86-64 NASMアセンブリで独自実装を進めるブラウザだ。公開リポジトリでは、通常のWeb閲覧に加え、AIエージェントからの操作も意識した機能を掲げている。

[0.10.1の配布版](https://github.com/abedelez/assemblium/releases/tag/v0.10.1)を展開すると、実行ファイルは1MB未満だった。Linux版の起動はできたが、私の環境ではGoogleのページを開くことができなかった。小さい実行ファイルが、そのまま広い互換性を意味するわけではない。

実際にどのようなページを表示できるか、今後の版でも検証していくつもりだ。

## SZ6で得られた観測値

2026年12月30日に取得した値をまとめる。これは同一ページ・同一条件で実施した性能ベンチマークではなく、それぞれを実際に起動した際の参考記録である。

| 対象 | CPU | メモリ | 計測方法 |
|---|---:|---:|---|
| OBSOS 001.6 | 1.76% | 289.5 MiB | Docker全体 |
| OBSOS 001.7 | 1.28% | 177.5 MiB | Docker全体 |
| Servo 0.9.0 | 4.7% | 206.8 MiB | プロセスのRSS |
| Assemblium 0.10.1 | 11.2% | 147.1 MiB | プロセスのRSS |
| Chrome＋AI-Browser関連・初回 | 16.9% | 2,232.7 MiB | 42プロセスのRSS合計 |
| Chrome＋AI-Browser関連・再測定 | 15.6% | 1,816.0 MiB | 42プロセスのRSS合計 |

OBSOSは `docker stats --no-stream`、その他は `ps -C ... -o pid,comm,%cpu,%mem,rss` で取得した。OBSOSではネットワークI/Oが0Bだった。LinuxのRSSをKiBからMiBに換算している。

`ps` のCPU値は起動後の平均であり、Dockerの短期計測とは異なる。また複数プロセスのRSSには共有メモリの重複が含まれうる。ChromeとAI-Browser関連の値は、名前で抽出したプロセスの合計であり、AI-Browser単体の消費量ではない。数値から単純な性能順位を決めることはできない。

それでもOBSOSの001.6と001.7で、メモリ測定値に112MiBの差があったことは興味深い。今後も同じ条件で再測定していきたい。

### 測定値をグラフで見る

集計対象が異なるため、以下は測定方法ごとに分けて表示する。棒はゼロを起点とし、各グラフ内で共通の目盛りを使用している。

{{< bar-chart title="OBSOS — コンテナのメモリ使用量" unit="MiB" max="300" >}}
[
  {"label":"001.6","value":"289.5"},
  {"label":"001.7","value":"177.5"}
]
{{< /bar-chart >}}

{{< bar-chart title="OBSOS — DockerのCPU使用率" unit="%" max="2" >}}
[
  {"label":"001.6","value":"1.76"},
  {"label":"001.7","value":"1.28"}
]
{{< /bar-chart >}}

{{< bar-chart title="Linuxネイティブ版 — 単一プロセスのRSS" unit="MiB" max="250" >}}
[
  {"label":"Servo 0.9.0","value":"206.8"},
  {"label":"Assemblium 0.10.1","value":"147.1"}
]
{{< /bar-chart >}}

{{< bar-chart title="Chrome＋AI-Browser関連 — RSS合計" unit="MiB" max="2500" >}}
[
  {"label":"初回（42プロセス）","value":"2232.7"},
  {"label":"再測定（42プロセス）","value":"1816.0"}
]
{{< /bar-chart >}}

数値は個々の観測結果であり、試験ページや稼働時間を統一した対照実験ではない。特にChrome＋AI-Browser関連には共有メモリの重複が含まれうる。

## AI常駐環境は別の視点を必要とする

NeXT Monitorを使った別の観測では、同じAI-Browser上でMuseを待機させていると思われる状態では3.0%、利用中には38.5%や57%、最大で155%を記録した。1論理CPUを100%とする表示で、155%は全4論理CPUに対して約38.75%に相当する。これらは瞬間的な観測値であり、同じ条件を再現した測定ではない。

最も軽い状態だけを見て選ぶのではなく、負荷が上がったときの応答性、その持続時間、処理が終わった後に待機状態へ戻るかを見る必要がある。軽さだけではなく、実際にどれだけ仕事ができるのか。そこを考えていきたい。

## Active Browserを始める

手元のFirefoxも162.0.2となっていた。12月末のブラウザ環境は、これから変化を追っていく一つの基準点になる。

Active Browserは、特定の開発プロジェクトに従属するものではない。各開発元の意図や設計を紹介し、自分の機材での成功も失敗も記録する。新しい版が出れば、その都度検証を追加する。検証の最中に生まれた着想も、それがまだ構想段階であることを明確にしたうえで残していく。

ブラウザの開発、実機検証、そして省資源化。これらをつなぐ場所として、Active Browserを始めることにした。

## 関連記事

- [OBSOS日本語版 001〜001.8 版ごとの記録](/posts/2026-12-30-obsos-ja-version-history/)

## 参照資料

- [Servo 0.9.0の公式リリース記事](https://servo.org/blog/2026/12/11/servo-0.9.0-release/)
- [OBSOS原作者によるServoコミュニティへの投稿](https://github.com/servo/servo/discussions/50749)
- [OBSOS日本語版 001.7のビルド記録](https://github.com/rareutsu-cui/OBSOS/actions/runs/52688370015)
- [Assemblium公式リポジトリ](https://github.com/abedelez/assemblium)
- [Assemblium 0.10.1](https://github.com/abedelez/assemblium/releases/tag/v0.10.1)
- [MozillaのFirefox 162.0.2公式配布ディレクトリ](https://releases.mozilla.org/pub/firefox/releases/162.0.2/)

実機測定・観測日：2026年12月30日。Servo、OBSOS初期版などの一部検証は12月29日から継続して実施。

# README

# ユメノハゲームズファン広場

## 公開URL

[ユメノハゲームズファン広場](https://3.114.37.0/)

## サイト概要

### サイトテーマ

架空のゲーム会社「ユメノハゲームズ」の作品について、感想や攻略情報を共有し、ファン同士が交流できるコミュニティサイトです。

### テーマを選んだ理由

私はゲームが好きで、プレイした感想や攻略情報をほかの人と共有できるサイトを作りたいと考えました。

SNSではさまざまな話題が混在するため、特定のゲームに関する情報をまとめて探したい人にとって、目的の投稿を見つけにくい場合があります。

また、同じゲームが好きな人と感想を語り合いたい人や、攻略で困ったことを質問したい人にも、作品ごとに交流できる場所があると便利だと考えました。

そこで、ゲームごとに感想・攻略記事・質問をまとめ、コメントを通じて情報交換できるコミュニティサイトを制作したいと考えました。

掲載する会社とゲームは架空のものとし、オリジナルの設定を用意します。

### ターゲットユーザー

- 対象のゲームが好きで、ほかのファンと交流したい人
- プレイしたゲームの感想や攻略情報を投稿したい人
- 攻略情報を探したり、分からないことを質問したりしたい人

### 主な利用シーン

- ゲームをプレイした感想を投稿し、ほかの人と語り合いたい時
- ゲームの攻略情報を探したい時
- 攻略で困ったことを質問し、ほかのユーザーに相談したい時
- 気になるゲームについて、ほかの人の感想を読みたい時

## 主な機能

### 実装済みの機能

- トップ・Aboutページ
- Rails標準認証による会員登録・ログイン・ログアウト
- 投稿の作成・一覧表示・詳細表示・編集・削除
- 投稿者本人だけが投稿を編集・更新・削除できる制限
- マイページでのユーザー情報・自分の投稿一覧の表示
- 投稿者名からユーザー詳細へ移動し、そのユーザーの投稿一覧を表示
- ユーザー詳細ではメールアドレスを表示せず、本人だけにユーザー情報の編集リンクを表示
- 名前・メールアドレスの編集
- 退会機能（アカウントと自分の投稿の削除）
- 入力内容のチェックとエラーメッセージの表示
- ゲストログイン（ユーザー情報の編集・退会を制限）
- 投稿のタイトル・本文のキーワード検索
- ユーザー名の部分一致検索とユーザー詳細への移動（ゲストアカウントを検索結果から除外）
- コメントの投稿・表示・削除（コメントの削除は投稿した本人と管理者のみ）

## グループ機能
- ユーザーは、ゲーム作品や攻略テーマに関する交流グループを作成できます。
- 他のユーザーはグループへの参加を申請でき、グループ作成者が承認・拒否を行います。
- 参加メンバーはグループ内で投稿し、情報交換できます。
- 管理者はグループ一覧を確認し、不適切なグループを削除できます。

## 設計書

以下の設計書には、追加実装予定の機能も含まれています。

- [画面遷移図（UI Flows／draw.io）](https://drive.google.com/file/d/1dinPTQQnlWroSXG0Vg7pMxm057fq4bTS/view?usp=drive_link)
- [ER図（draw.io）](https://drive.google.com/file/d/1LW2YsIArYXVuYn6yWktKvbW2hzu3CU82/view?usp=drive_link)
- [テーブル定義書](https://docs.google.com/spreadsheets/d/17-sILj_3Pq0YMezXX099sLo3bZ-f29ip_7ncvQyAYUA/edit?usp=drive_link)
- [アプリケーション詳細設計書](https://docs.google.com/spreadsheets/d/1qBisBmgVdk2RMkj0wOl7ofc10DZLHOsEnG23vwI-H3M/edit?usp=drive_link)

## 開発環境

- OS：Linux（Ubuntu）
- 言語：HTML、CSS、JavaScript、Ruby、SQL
- フレームワーク：Ruby on Rails
- データベース：SQLite3（開発環境）
- IDE：Visual Studio Code
- 開発環境：AWS EC2
- バージョン管理：Git・GitHub

## 開発環境の確認用データ

開発環境のプロジェクト直下で実行します。

```bash
RAILS_ENV=development bin/rails db:seed
```

確認用ユーザー3人・投稿3件・コメント3件を用意します。初回作成時のパスワードは、3人とも `seedpass123` です。

| メールアドレス | 名前 | 用途 |
| --- | --- | --- |
| seed-player-1@example.com | 確認プレイヤー1 | 自分の投稿・編集・削除の確認 |
| seed-player-2@example.com | 確認プレイヤー2 | 他人の投稿・コメントの権限確認 |
| seed-reader@example.com | 投稿なしの確認ユーザー | 投稿がないユーザー詳細の確認 |

## 本番環境

- アプリケーションサーバー：AWS EC2（Ubuntu）・Puma
- Webサーバー：Nginx
- データベース：Amazon RDS for MySQL（アプリケーションの主要データ）
- キャッシュ・ジョブ・WebSocket用データベース：SQLite3
- 公開アドレス：Elastic IP
- HTTPS：Let's EncryptのIPアドレス証明書・Certbotによる自動更新
- プロセス管理：systemd



## 使用素材

著作権を考慮し、架空の会社・ゲーム・データを扱います。

今後、実在する画像や素材を利用する場合は、利用条件を確認し、必要な許諾を得たうえで使用します。

## 画像素材

画像素材：StockSnap.io（CC0）

- みどりのフェアウェイのカバー: [StockSnap.io](https://stocksnap.io/photo/golf-course-SUTWB4GGSR)
- 坂道喫茶 ひとやすみのカバー: [StockSnap.io](https://stocksnap.io/photo/coffee-hot-5JVPSVP7EI)
- 潮風市計画のカバー: [StockSnap.io](https://stocksnap.io/photo/coastal-landscape-XPLCVDH0Q8)
- 波間の開拓記のカバー: [StockSnap.io](https://stocksnap.io/photo/landscape-beach-FZQ7AJBZPE)
- EM -EirthMoon-のカバー: [StockSnap.io](https://stocksnap.io/photo/moon-craters-OHYSVCPGJK)
- ロゴ: [StockSnap.io](https://stocksnap.io/photo/leaf-old-JM0WITD1U9)

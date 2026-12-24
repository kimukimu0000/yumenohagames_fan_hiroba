# 初期データの投入。ゲームのseedを読み込み、確認用の会員・投稿・コメントは開発とテストで投入する。
# 開発用の確認データです。既存の会員・投稿・コメントは削除しません。
# 架空ゲームのデータは、グループ機能を実装した後に追加します。
load Rails.root.join("db/seeds/games.rb")

if Rails.env.development? || Rails.env.test?
  ApplicationRecord.transaction(requires_new: true) do
    users = [
      [ "seed-player-1@example.com", "確認プレイヤー1" ],
      [ "seed-player-2@example.com", "確認プレイヤー2" ],
      [ "seed-reader@example.com", "投稿なしの確認ユーザー" ]
    ].map do |email, name|
      User.find_or_create_by!(email_address: email) do |user|
        user.name = name
        user.password = "seedpass123"
        user.password_confirmation = user.password
      end
    end

    posts = [
      [ users[0], "【seed】はじめての冒険", "ゲームの感想です。音楽や物語について話しましょう。" ],
      [ users[0], "【seed】序盤の攻略メモ", "序盤の攻略情報です。キーワード「攻略」で検索できます。" ],
      [ users[1], "【seed】お気に入りの音楽", "お気に入りの音楽について、感想を共有しましょう。" ]
    ].map do |user, title, body|
      Post.find_or_create_by!(user: user, title: title) do |post|
        post.body = body
      end
    end

    [
      [ users[1], posts[0], "【seed】私も物語が好きです。" ],
      [ users[0], posts[0], "【seed】感想ありがとうございます。" ],
      [ users[0], posts[2], "【seed】音楽の感想も聞かせてください。" ]
    ].each do |user, post, body|
      Comment.find_or_create_by!(user: user, post: post, body: body)
    end
  end

  puts "開発用seedを読み込みました。ユーザー3人・投稿3件・コメント3件を確認できます。"
  puts "既存データは削除・上書きしていません。ログイン情報はREADMEを参照してください。"
else
  puts "確認用seedは開発・テスト環境専用です。#{Rails.env}環境ではデータを変更しません。"
end

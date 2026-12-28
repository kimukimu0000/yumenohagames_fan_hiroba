# コメントを投稿と会員に紐づけ、本文の入力を検証する。
class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :post

  # 空文字と空白だけの本文を保存前に拒否する。フォーム以外からの送信にも適用される。
  validates :body, presence: true
end

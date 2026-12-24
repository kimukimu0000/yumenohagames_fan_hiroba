# コメントを投稿と会員に紐づけ、本文の入力を検証する。
class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :post

  validates :body, presence: true
end

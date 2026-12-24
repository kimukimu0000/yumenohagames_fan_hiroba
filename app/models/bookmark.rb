# 会員と保存した投稿を結ぶ中間モデル。組み合わせの重複はDBの一意インデックスで制限する。
class Bookmark < ApplicationRecord
  belongs_to :post
  belongs_to :user
end

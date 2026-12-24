# 投稿とタグを結ぶ中間モデル。1件の投稿に複数のタグを付けるための関連。
class PostTagging < ApplicationRecord
  belongs_to :post
  belongs_to :tag
end

# postsにgameへの参照を追加する。ゲーム削除時は外部キーのon_delete: :nullifyで投稿のgame_idを空にする。
class AddGameToPosts < ActiveRecord::Migration[8.1]
  def change
    add_reference :posts, :game, foreign_key: { on_delete: :nullify }
  end
end

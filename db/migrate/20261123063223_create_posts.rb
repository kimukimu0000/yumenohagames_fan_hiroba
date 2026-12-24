# DB構造を変更する履歴。対象はposts。適用順はファイル名の日時で決まる。
class CreatePosts < ActiveRecord::Migration[8.0]
  def change
    create_table :posts do |t|
      t.references :user, null: false, foreign_key: true, type: :bigint
      t.string :title, null: false
      t.text :body, null: false

      t.timestamps
    end
  end
end

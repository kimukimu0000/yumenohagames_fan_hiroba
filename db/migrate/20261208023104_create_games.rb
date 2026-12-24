# DB構造を変更する履歴。対象はgames。適用順はファイル名の日時で決まる。
class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.string :cover_image, null: false
      t.string :genre
      t.text :synopsis
      t.date :released_on
      t.timestamps
    end

    add_index :games, :slug, unique: true
  end
end

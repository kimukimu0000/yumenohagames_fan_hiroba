# DB構造を変更する履歴。対象はbookmarks。適用順はファイル名の日時で決まる。
class CreateBookmarks < ActiveRecord::Migration[8.1]
  def change
    create_table :bookmarks do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true, index: false
      t.timestamps

      t.index %i[user_id post_id], unique: true
    end
  end
end

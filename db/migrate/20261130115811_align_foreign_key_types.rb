# DB構造を変更する履歴。対象はalign_foreign_key_types。適用順はファイル名の日時で決まる。
class AlignForeignKeyTypes < ActiveRecord::Migration[8.1]
  def up
    change_column :comments, :user_id, :bigint, null: false
    change_column :comments, :post_id, :bigint, null: false
    change_column :sessions, :user_id, :bigint, null: false
  end

  def down
    change_column :sessions, :user_id, :integer, null: false
    change_column :comments, :post_id, :integer, null: false
    change_column :comments, :user_id, :integer, null: false
  end
end

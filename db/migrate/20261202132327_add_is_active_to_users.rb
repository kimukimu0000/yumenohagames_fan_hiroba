# DB構造を変更する履歴。対象はusers。適用順はファイル名の日時で決まる。
class AddIsActiveToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :is_active, :boolean, default: true, null: false
  end
end

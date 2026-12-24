# DB構造を変更する履歴。対象はgroups。適用順はファイル名の日時で決まる。
class CreateGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :groups do |t|
      t.references :creator, null: false, foreign_key: { to_table: :users }
      t.string :name, null: false
      t.text :description, null: false
      t.timestamps
    end
  end
end

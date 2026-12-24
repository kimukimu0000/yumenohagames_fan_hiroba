# DB構造を変更する履歴。対象はgroup_members。適用順はファイル名の日時で決まる。
class CreateGroupMembers < ActiveRecord::Migration[8.1]
  def up
    create_table :group_members do |t|
      t.references :group, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.integer :status, default: 0, null: false
      t.timestamps
    end

    add_index :group_members, %i[group_id user_id], unique: true

    groups_table = connection.quote_table_name(:groups)
    members_table = connection.quote_table_name(:group_members)

    execute <<~SQL
      INSERT INTO #{members_table} (group_id, user_id, status, created_at, updated_at)
      SELECT id, creator_id, 1, created_at, created_at
      FROM #{groups_table}
      WHERE creator_id IS NOT NULL
    SQL
  end

  def down
    drop_table :group_members
  end
end

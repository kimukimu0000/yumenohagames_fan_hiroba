# 作成者の退会後もグループを保持できるようにするDB変更。
class AllowGroupsWithoutCreator < ActiveRecord::Migration[8.1]
  def up
    remove_foreign_key :groups, :users, column: :creator_id
    change_column_null :groups, :creator_id, true
    add_foreign_key :groups, :users, column: :creator_id, on_delete: :nullify
  end

  def down
    groups_table = connection.quote_table_name(:groups)
    if connection.select_value("SELECT 1 FROM #{groups_table} WHERE creator_id IS NULL LIMIT 1")
      raise ActiveRecord::IrreversibleMigration, "作成者のいないグループがあります"
    end

    remove_foreign_key :groups, :users, column: :creator_id
    change_column_null :groups, :creator_id, false
    add_foreign_key :groups, :users, column: :creator_id
  end
end

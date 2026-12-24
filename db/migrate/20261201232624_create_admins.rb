# DB構造を変更する履歴。対象はadmins。適用順はファイル名の日時で決まる。
class CreateAdmins < ActiveRecord::Migration[8.1]
  def change
    create_table :admins do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.timestamps
    end

    add_index :admins, :email, unique: true
  end
end

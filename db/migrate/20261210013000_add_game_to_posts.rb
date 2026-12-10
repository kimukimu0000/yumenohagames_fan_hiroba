class AddGameToPosts < ActiveRecord::Migration[8.1]
  def change
    add_reference :posts, :game, foreign_key: { on_delete: :nullify }
  end
end

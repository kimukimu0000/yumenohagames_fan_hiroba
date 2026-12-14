class AllowGamesWithoutBundledCover < ActiveRecord::Migration[8.1]
  def up
    change_column_null :games, :cover_image, true
  end

  def down
    change_column_null :games, :cover_image, false, ""
  end
end

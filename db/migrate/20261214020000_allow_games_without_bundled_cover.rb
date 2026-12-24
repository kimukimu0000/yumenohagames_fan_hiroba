# 画像なし・アップロード画像付きゲームに対応するため、既存画像パスcover_imageのNULLを許可する。
class AllowGamesWithoutBundledCover < ActiveRecord::Migration[8.1]
  def up
    change_column_null :games, :cover_image, true
  end

  def down
    change_column_null :games, :cover_image, false, ""
  end
end

# ゲームの画像表示元を選ぶ。アップロードがあれば専用配信URL、なければ既存画像パスを返す。
module GamesHelper
  # 画像添付があればGamesControllerの配信URL、なければ旧来の画像パスを選ぶ。
  def game_cover_source(game)
    game.cover.attached? ? cover_game_path(game.slug) : game.cover_image.presence
  end
end

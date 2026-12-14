module GamesHelper
  def game_cover_source(game)
    game.cover.attached? ? cover_game_path(game.slug) : game.cover_image.presence
  end
end

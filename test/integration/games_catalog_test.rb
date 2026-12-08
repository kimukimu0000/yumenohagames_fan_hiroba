require "test_helper"

class GamesCatalogTest < ActionDispatch::IntegrationTest
  test "未ログインでも作品一覧から詳細を開ける" do
    game = Game.create!(
      title: "EM -EirthMoon-",
      slug: "em-eirthmoon",
      cover_image: "games/em-eirthmoon.jpg",
      genre: "SF",
      synopsis: "月面都市からの宣戦布告で航路が途絶える。",
      released_on: Date.new(2025, 11, 14)
    )

    get games_path
    assert_response :success
    assert_select "nav a[href='#{games_path}']", text: "ゲーム一覧"
    assert_select "a[href='#{game_path(game.slug)}']", text: game.title
    assert_select ".badge", text: "SF"

    get game_path(game.slug)
    assert_response :success
    assert_select "h1", text: game.title
    assert_select "dt", text: "ジャンル"
    assert_select "dd", text: "SF"
    assert_select "time[datetime='2025-11-14']", text: "2025年11月14日"
    assert_select "p", text: game.synopsis
  end

  test "ゲームのseedは再実行しても作品が増えない" do
    seed = Rails.root.join("db/seeds/games.rb")
    assert_difference "Game.count", 5 do
      load seed
    end

    assert_no_difference "Game.count" do
      load seed
    end

    assert_equal 4, Game.where(genre: "運営").count
    assert_equal "SF", Game.find_by!(slug: "em-eirthmoon").genre
  end
end

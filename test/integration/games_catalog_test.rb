# 自動テスト。主な確認項目は「未ログインでも作品一覧から詳細を開ける」「作品の投稿一覧は作品・キーワード・タグで絞り込み、保存後も絞り込みが残る」「作品を選んで新規投稿でき、編集で関連を解除できる」。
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
    assert_select "a[href=?]", posts_path(game: game.slug), text: "このゲームの投稿一覧"

    get posts_path(game: game.slug)
    assert_redirected_to new_session_path
  end

  test "作品の投稿一覧は作品・キーワード・タグで絞り込み、保存後も絞り込みが残る" do
    game = Game.create!(title: "潮風市計画", slug: "shiokaze-city", cover_image: "games/shiokaze-city.jpg")
    another_game = Game.create!(title: "波間の開拓記", slug: "namima-frontier", cover_image: "games/namima-frontier.jpg")
    member = users(:one)
    matching = member.posts.create!(title: "港の攻略", body: "港を整備する", game: game, tag_list: "攻略")
    member.posts.create!(title: "港の感想", body: "港を整備する", game: game, tag_list: "感想")
    member.posts.create!(title: "山の攻略", body: "宿を整備する", game: game, tag_list: "攻略")
    member.posts.create!(title: "別作品の港", body: "港を整備する", game: another_game, tag_list: "攻略")
    member.posts.create!(title: "ゲーム未指定の港", body: "港を整備する", tag_list: "攻略")
    post session_path, params: { email_address: member.email_address, password: "password" }

    filters = { game: game.slug, keyword: "港", tag: "攻略" }
    get posts_path(filters)
    assert_response :success
    assert_select "h1", text: "潮風市計画の投稿一覧"
    assert_select "input[name=game][value=?]", game.slug
    assert_select "a[href=?]", posts_path(game: game.slug), text: "検索を解除"
    assert_select "article.card", count: 1 do
      assert_select "h2 a[href=?]", post_path(matching)
      assert_select "a[href=?]", posts_path(tag: "攻略", game: game.slug), text: "攻略"
      assert_select "form[action=?]", post_bookmark_path(matching, filters.merge(return_to: "posts"))
    end

    post post_bookmark_path(matching, filters.merge(return_to: "posts"))
    assert_redirected_to posts_path(filters)
  end

  test "作品を選んで新規投稿でき、編集で関連を解除できる" do
    game = Game.create!(title: "潮風市計画", slug: "shiokaze-city", cover_image: "games/shiokaze-city.jpg")
    member = users(:one)
    post session_path, params: { email_address: member.email_address, password: "password" }

    get posts_path(game: game.slug)
    assert_select "p", text: "このゲームに関連する投稿はまだありません。"
    assert_select "a[href=?]", new_post_path(game: game.slug), text: "新規投稿"

    get new_post_path(game: game.slug)
    assert_select "select[name='post[game_id]'] option[selected][value=?]", game.id.to_s

    post posts_path, params: { post: { title: "港を作るコツ", body: "道を引きます。", game_id: game.id } }
    entry = member.posts.find_by!(title: "港を作るコツ")
    assert_equal game, entry.game
    assert_redirected_to post_path(entry)
    follow_redirect!
    assert_select "a[href=?]", game_path(game.slug), text: game.title

    patch post_path(entry), params: { post: { game_id: Game.maximum(:id) + 1 } }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /選択したゲームが見つかりません/
    assert_equal game, entry.reload.game

    patch post_path(entry), params: { post: { game_id: "" } }
    assert_redirected_to post_path(entry)
    assert_nil entry.reload.game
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

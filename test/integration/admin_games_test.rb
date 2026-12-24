# 自動テスト。主な確認項目は「一般会員はゲーム登録画面を開けず登録もできない」「管理者が画像付きで登録したゲームを未ログインの利用者も閲覧できる」「空のタイトルは保存せずカバー画像を省略して登録できる」。
require "test_helper"

class AdminGamesTest < ActionDispatch::IntegrationTest
  setup do
    @password = "admin-test-password"
    @admin = Admin.create!(email: "game-admin@example.com", password: @password)
  end

  test "一般会員はゲーム登録画面を開けず登録もできない" do
    post session_path, params: { email_address: users(:one).email_address, password: "password" }

    get new_admin_game_path
    assert_redirected_to admin_login_path

    assert_no_difference "Game.count" do
      post admin_games_path, params: { game: { title: "追加できないゲーム" } }
    end
    assert_redirected_to admin_login_path
  end

  test "管理者が画像付きで登録したゲームを未ログインの利用者も閲覧できる" do
    sign_in_admin
    follow_redirect!
    assert_select "a[href=?]", new_admin_game_path, text: "ゲームを追加する"
    get new_admin_game_path
    assert_select "form[action=?][enctype='multipart/form-data']", admin_games_path

    cover_path = Rails.root.join("app/assets/images/games/em-eirthmoon.jpg")
    cover = Rack::Test::UploadedFile.new(cover_path, "image/jpeg", true)
    title = "新しい作品"

    assert_difference "Game.count", 1 do
      post admin_games_path, params: {
        game: { title: title, genre: "SF", released_on: "2026-12-14", synopsis: "月面を探索する。", cover: cover }
      }
    end

    game = Game.find_by!(title: title)
    assert game.cover.attached?
    assert_redirected_to game_path(game.slug)
    follow_redirect!
    assert_select "[role=status]", text: "ゲームを登録しました。"
    delete admin_logout_path

    get games_path
    assert_select "a[href=?]", game_path(game.slug), text: title
    get game_path(game.slug)
    assert_select "h1", text: title
    assert_select "img[src=?]", cover_game_path(game.slug)
    assert_select "a[href=?]", posts_path(game: game.slug), text: "このゲームの投稿一覧"

    get cover_game_path(game.slug)
    assert_response :success
    assert_equal "image/jpeg", response.media_type
    assert_equal File.binread(cover_path), response.body.b
  end

  test "空のタイトルは保存せずカバー画像を省略して登録できる" do
    sign_in_admin

    assert_no_difference "Game.count" do
      post admin_games_path, params: { game: { title: "", genre: "運営" } }
    end
    assert_response :unprocessable_entity
    assert_select "[role=alert]"
    assert_select "input[name='game[genre]'][value='運営']"

    assert_difference "Game.count", 1 do
      post admin_games_path, params: { game: { title: "画像なしの新作" } }
    end
    follow_redirect!
    assert_response :success
    assert_select "h1", text: "画像なしの新作"
    assert_select "article img", count: 0

    get cover_game_path(Game.find_by!(title: "画像なしの新作").slug)
    assert_response :not_found
  end

  test "対応外の画像は保存しない" do
    sign_in_admin
    cover = Rack::Test::UploadedFile.new(Rails.root.join("public/icon.svg"), "image/svg+xml")

    assert_no_difference [ "Game.count", "ActiveStorage::Attachment.count" ] do
      post admin_games_path, params: { game: { title: "画像形式の確認", cover: cover } }
    end
    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /JPEG・PNG・WebP/
  end

  private

  def sign_in_admin
    post admin_login_path, params: { email: @admin.email, password: @password }
  end
end

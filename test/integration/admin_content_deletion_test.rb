# 自動テスト。主な確認項目は「管理者がゲームを削除しても関連投稿とコメントは残る」「管理者が投稿を削除するとコメントや画像も削除される」「一般会員は管理一覧を開けずゲームも投稿も削除できない」。
require "test_helper"

class AdminContentDeletionTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @entry = posts(:one)
    @game = Game.create!(title: "管理者テスト用ゲーム", slug: "moderation-test")
    @entry.update!(game: @game)
  end

  test "管理者がゲームを削除しても関連投稿とコメントは残る" do
    cover = attach_image(@game.cover)
    sign_in_admin
    follow_redirect!
    assert_select "a[href=?]", admin_games_path, text: "ゲーム管理"

    get admin_games_path
    assert_response :success
    assert_select "a[href=?]", game_path(@game.slug), text: @game.title
    assert_select "form[action=?][data-turbo-confirm] button", admin_game_path(@game), text: "削除"

    assert_no_difference [ "Post.count", "Comment.count" ] do
      perform_enqueued_jobs(only: ActiveStorage::PurgeJob) { delete admin_game_path(@game) }
    end

    assert_redirected_to admin_games_path
    assert_not Game.exists?(@game.id)
    assert_nil @entry.reload.game_id
    assert_not ActiveStorage::Blob.exists?(cover.id)
    follow_redirect!
    assert_select "[role=status]", text: "ゲームを削除しました。"
    get games_path
    assert_select "a[href=?]", game_path(@game.slug), count: 0
  end

  test "管理者が投稿を削除するとコメントや画像も削除される" do
    @entry.update!(body: "管理者が確認する投稿本文", tag_list: "攻略")
    image = attach_image(@entry.images)
    bookmark = Bookmark.create!(user: users(:two), post: @entry)
    comment = comments(:one)
    post_tagging = @entry.post_taggings.first
    sign_in_admin
    follow_redirect!
    assert_select "a[href=?]", admin_posts_path, text: "投稿管理"

    get admin_posts_path
    assert_response :success
    assert_select "form[action=?][data-turbo-confirm] button", admin_post_path(@entry), text: "削除"
    assert_select "details p", text: @entry.body

    perform_enqueued_jobs(only: ActiveStorage::PurgeJob) { delete admin_post_path(@entry) }

    assert_redirected_to admin_posts_path
    assert_not Post.exists?(@entry.id)
    assert_not Comment.exists?(comment.id)
    assert_not Bookmark.exists?(bookmark.id)
    assert_not PostTagging.exists?(post_tagging.id)
    assert_not ActiveStorage::Blob.exists?(image.id)
    assert Game.exists?(@game.id)
    follow_redirect!
    assert_select "[role=status]", text: "投稿を削除しました。"
  end

  test "一般会員は管理一覧を開けずゲームも投稿も削除できない" do
    post session_path, params: { email_address: users(:one).email_address, password: "password" }
    get users_path
    assert_response :success

    [ admin_games_path, admin_posts_path ].each do |path|
      get path
      assert_redirected_to admin_login_path
    end

    assert_no_difference [ "Game.count", "Post.count" ] do
      [ admin_game_path(@game), admin_post_path(@entry) ].each do |path|
        delete path
        assert_redirected_to admin_login_path
      end
    end
  end

  private

  def sign_in_admin
    password = "admin-test-password"
    admin = Admin.create!(email: "admin-content-test@example.com", password: password)
    post admin_login_path, params: { email: admin.email, password: password }
  end

  def attach_image(attachment)
    path = Rails.root.join("app/assets/images/games/em-eirthmoon.jpg")
    blob = File.open(path) do |file|
      ActiveStorage::Blob.create_and_upload!(io: file, filename: path.basename.to_s)
    end
    attachment.attach(blob)
    blob
  end
end

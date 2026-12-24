# 自動テスト。主な確認項目は「投稿一覧と詳細の投稿者名からユーザー詳細へ移動できる」「他人の詳細にはその人の投稿だけを表示し非公開情報と編集操作は表示しない」「本人のユーザー詳細から本人の編集画面を開ける」。
require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @viewer = users(:one)
    @author = users(:two)

    post session_path, params: {
      email_address: @viewer.email_address,
      password: "password"
    }
  end

  test "投稿一覧と詳細の投稿者名からユーザー詳細へ移動できる" do
    get posts_path
    assert_response :success
    assert_select "a[href=?]", user_path(@author), text: @author.name

    get post_path(posts(:two))
    assert_response :success
    assert_select "a[href=?]", user_path(@author), text: @author.name
  end

  test "他人の詳細にはその人の投稿だけを表示し非公開情報と編集操作は表示しない" do
    get user_path(@author)

    assert_response :success
    assert_select "h1", "ユーザー詳細"
    assert_select "h2", @author.name
    assert_select "article a[href=?]", post_path(posts(:two)), count: 1
    assert_select "article a[href=?]", post_path(posts(:one)), count: 0
    assert_not_includes response.body, @author.email_address
    assert_not_includes response.body, @author.password_digest
    assert_select "a[href=?]", edit_mypage_path, count: 0
    assert_select "form[action=?]", mypage_path, count: 0
  end

  test "本人のユーザー詳細から本人の編集画面を開ける" do
    get user_path(@viewer)

    assert_response :success
    assert_select "a[href=?]", edit_mypage_path, count: 1
    assert_not_includes response.body, @viewer.email_address
  end

  test "マイページには引き続きログイン中の本人の情報と投稿を表示する" do
    get mypage_path, params: { id: @author.id }

    assert_response :success
    assert_select "h1", "マイページ"
    assert_includes response.body, @viewer.email_address
    assert_not_includes response.body, @author.email_address
    assert_select "article a[href=?]", post_path(posts(:one)), count: 1
    assert_select "article a[href=?]", post_path(posts(:two)), count: 0
    assert_select "a[href=?]", edit_mypage_path, count: 1
  end

  test "他人の詳細を見た後でも編集と更新の対象は本人のままになる" do
    get user_path(@author)
    get edit_mypage_path, params: { id: @author.id }
    assert_select "input[name='user[email_address]'][value=?]", @viewer.email_address

    author_attributes = @author.attributes
    patch mypage_path, params: {
      id: @author.id,
      user: { id: @author.id, name: "Updated Viewer" }
    }

    assert_redirected_to mypage_path
    assert_equal "Updated Viewer", @viewer.reload.name
    assert_equal author_attributes, @author.reload.attributes
  end

  test "投稿がないユーザーの詳細にも空の状態を表示できる" do
    empty_author = User.create!(
      name: "Empty Author",
      email_address: "empty-author@example.com",
      password: "password",
      password_confirmation: "password"
    )

    get user_path(empty_author)

    assert_response :success
    assert_select "p", "まだ投稿がありません。"
    assert_select "article", count: 0
  end

  test "存在しないユーザーの詳細は404になる" do
    get user_path(id: 0)

    assert_response :not_found
  end

  test "未ログインではユーザー詳細を表示できない" do
    delete session_path
    get user_path(@author)

    assert_redirected_to new_session_path
  end

  test "ゲスト本人の詳細には編集リンクを表示しない" do
    delete session_path
    post guest_session_path
    get user_path(User.guest_account)

    assert_response :success
    assert_select "a[href=?]", edit_mypage_path, count: 0
  end
end

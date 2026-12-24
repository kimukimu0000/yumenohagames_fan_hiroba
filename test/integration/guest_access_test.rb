# 自動テスト。主な確認項目は「ゲストとしてログインできる」「ゲストのログイン状態は折りたたみメニューの外に表示される」「ゲストはユーザー情報の編集画面を開けない」。
require "test_helper"

class GuestAccessTest < ActionDispatch::IntegrationTest
  setup do
    post guest_session_path
    @guest = User.find_by!(email_address: User::GUEST_EMAIL)
  end

  test "ゲストとしてログインできる" do
    assert @guest.guest?
    assert_redirected_to mypage_path

    follow_redirect!
    assert_response :success
  end

  test "ゲストのログイン状態は折りたたみメニューの外に表示される" do
    [ root_path, games_path, posts_path, post_path(posts(:one)), mypage_path ].each do |path|
      get path
      assert_response :success
      assert_select ".site-header > .site-guest-status", text: "ゲストログイン中です"
      assert_select ".site-nav span", text: "ログイン中", count: 0
    end

    delete session_path
    get root_path
    assert_select ".site-guest-status", count: 0

    post session_path, params: { email_address: users(:one).email_address, password: "password" }
    get root_path
    assert_select ".site-guest-status", count: 0
    assert_select ".site-nav span", text: "ログイン中"
  end

  test "ゲストはユーザー情報の編集画面を開けない" do
    get edit_mypage_path

    assert_redirected_to mypage_path
    assert_equal "ゲストユーザーは情報の変更・退会ができません。",
                 flash[:alert]
  end

  test "ゲストはユーザー情報を更新できない" do
    original_name = @guest.name
    original_email = @guest.email_address

    patch mypage_path, params: {
      user: {
        name: "変更テスト",
        email_address: "changed@example.com"
      }
    }

    assert_redirected_to mypage_path

    @guest.reload
    assert_equal original_name, @guest.name
    assert_equal original_email, @guest.email_address
  end

  test "ゲストは退会できない" do
    assert_no_difference "User.count" do
      delete mypage_path
    end

    assert_redirected_to mypage_path
    assert User.exists?(@guest.id)
  end

  test "ゲストは投稿とコメントを閲覧できるがコメントフォームは表示されない" do
    post = posts(:one)
    get posts_path
    assert_response :success
    assert_select "a[href=?]", post_path(post)
    assert_select "a[href=?]", new_post_path, text: "新規投稿"

    get mypage_path
    assert_select "a[href=?]", new_post_path, text: "新規投稿"

    get post_path(post)
    assert_response :success
    assert_select "h1", text: post.title
    assert_select "#comments-heading", text: "コメント一覧"
    assert_select "form[action=?]", post_comments_path(post), count: 0
  end

  test "ゲストは新規投稿画面を見られるが直接リクエストしても投稿を作成できない" do
    get new_post_path
    assert_response :success
    assert_select "h1", text: "新規投稿"
    assert_select "p", text: /会員アカウントでログイン/
    assert_select "form[action=?]", posts_path do
      assert_select "input[name='post[title]'][disabled]"
      assert_select "textarea[name='post[body]'][disabled]"
      assert_select "select[name='post[game_id]'][disabled]"
      assert_select "input[name='post[tag_list]'][disabled]"
      assert_select "input[type=file][disabled]"
      assert_select "input[type=submit][disabled]"
    end

    assert_no_difference "Post.count" do
      post posts_path, params: { post: { title: "ゲスト投稿", body: "投稿本文" } }
    end
    assert_response :forbidden
  end

  test "これまでのゲスト投稿とコメントは閲覧でき、編集や削除はできない" do
    post = @guest.posts.create!(title: "既存のゲスト投稿", body: "投稿本文")
    comment = post.comments.create!(user: @guest, body: "既存のゲストコメント")

    get post_path(post)
    assert_response :success
    assert_select "p", text: comment.body
    assert_select "a[href=?]", edit_post_path(post), count: 0
    assert_select "form[action=?]", post_path(post), count: 0
    assert_select "form[action=?]", post_comment_path(post, comment), count: 0

    get edit_post_path(post)
    assert_response :forbidden
    patch post_path(post), params: { post: { title: "変更" } }
    assert_response :forbidden
    assert_equal "既存のゲスト投稿", post.reload.title

    assert_no_difference [ "Post.count", "Comment.count" ] do
      delete post_comment_path(post, comment)
      assert_response :forbidden
      delete post_path(post)
      assert_response :forbidden
    end
  end
end

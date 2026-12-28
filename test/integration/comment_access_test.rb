# 自動テスト。主な確認項目は「投稿者の指定を書き換えてもログイン中のユーザーで保存される」「投稿詳細にコメントの本文と投稿者名が表示される」「空白だけのコメントは保存できない」。
require "test_helper"

class CommentAccessTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @post = posts(:one)

    post session_path, params: {
      email_address: @user.email_address,
      password: "password"
    }
  end

  test "投稿者の指定を書き換えてもログイン中のユーザーで保存される" do
    assert_difference "Comment.count", 1 do
      post post_comments_path(@post), params: {
        comment: {
          body: "テストからのコメントです",
          user_id: users(:two).id
        }
      }
    end

    comment = Comment.find_by!(body: "テストからのコメントです")

    assert_equal @user.id, comment.user_id
    assert_equal @post.id, comment.post_id
    assert_redirected_to post_path(@post)
  end

    test "投稿詳細にコメントの本文と投稿者名が表示される" do
    author = users(:two)
    body = "投稿詳細に表示する確認用コメントです"
    Comment.create!(user: author, post: @post, body: body)

    get post_path(@post)

    assert_response :success
    assert_select "article", text: /#{Regexp.escape(body)}/, count: 1 do
      assert_select "p", text: "投稿者：#{author.name}"
      assert_select "p", text: body
    end
    assert_select "section[aria-labelledby='comments-heading'] + section[aria-labelledby='comment-form-heading']" do
      assert_select "textarea[name='comment[body]'][autofocus]", count: 0
    end
  end


  test "未入力や空白だけのコメントは日本語のエラーで保存を拒否する" do
    Bookmark.create!(user: @user, post: @post)

    [ "", "   ", "\n\t" ].each do |body|
      assert_no_difference "Comment.count" do
        post post_comments_path(@post), params: { comment: { body: body } }
      end

      assert_response :unprocessable_entity
      assert_select "section[aria-labelledby='comment-form-heading']" do
        assert_select '[role="alert"] li', text: "コメント本文を入力してください"
        assert_select "textarea[name='comment[body]'][required][autofocus]"
      end
      assert_select "button", text: "保存を解除"
      assert_select "span", text: "保存数 1"
    end
  end

  test "自分のコメントを削除できる" do
    comment = Comment.create!(
      user: @user, post: @post, body: "自分のコメント"
    )

    assert_difference "Comment.count", -1 do
      delete post_comment_path(@post, comment)
    end

    assert_not Comment.exists?(comment.id)
    assert_redirected_to post_path(@post)
  end

  test "他のユーザーのコメントは削除できない" do
    comment = Comment.create!(
      user: users(:two), post: @post, body: "他の人のコメント"
    )

    assert_no_difference "Comment.count" do
      delete post_comment_path(@post, comment)
    end

    assert_response :not_found
    assert Comment.exists?(comment.id)
  end

  test "ゲストログイン後もコメントを投稿できない" do
    delete session_path
    post guest_session_path

    assert_no_difference "Comment.count" do
      post post_comments_path(@post), params: {
        comment: { body: "ゲストの投稿確認用コメントです" }
      }
    end

    assert_response :forbidden
  end

  test "未ログインではコメントを投稿できない" do
    delete session_path

    assert_no_difference "Comment.count" do
      post post_comments_path(@post), params: {
        comment: { body: "未ログインからのコメント" }
      }
    end

    assert_redirected_to new_session_path
  end
end

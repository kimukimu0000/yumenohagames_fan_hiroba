# 自動テスト。主な確認項目は「管理者はコメント管理を開いてコメントを削除できる」「一般会員は管理者用の一覧を開けずコメントも削除できない」。
require "test_helper"

class AdminCommentsTest < ActionDispatch::IntegrationTest
  setup do
    @author = users(:one)
    @post = posts(:one)
    @comment = Comment.create!(
      user: @author,
      post: @post,
      body: "管理画面の削除確認用コメントです"
    )
  end

  test "管理者はコメント管理を開いてコメントを削除できる" do
    admin_password = "admin-test-password"
    admin = Admin.create!(
      email: "admin-comments-test@example.com",
      password: admin_password
    )

    post admin_login_path, params: {
      email: admin.email,
      password: admin_password
    }

    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "a[href='#{admin_comments_path}']", text: "コメント管理"

    get admin_comments_path
    assert_response :success
    assert_select "tr", text: /#{Regexp.escape(@comment.body)}/, count: 1 do
      assert_select "td", text: @author.name
      assert_select "td", text: @post.title
    end

    assert_difference "Comment.count", -1 do
      delete admin_comment_path(@comment)
    end

    assert_redirected_to admin_comments_path
    assert_not Comment.exists?(@comment.id)
  end

  test "一般会員は管理者用の一覧を開けずコメントも削除できない" do
    post session_path, params: {
      email_address: @author.email_address,
      password: "password"
    }

    get users_path
    assert_response :success

    get admin_comments_path
    assert_redirected_to admin_login_path

    assert_no_difference "Comment.count" do
      delete admin_comment_path(@comment)
    end

    assert_redirected_to admin_login_path
    assert Comment.exists?(@comment.id)
  end
end

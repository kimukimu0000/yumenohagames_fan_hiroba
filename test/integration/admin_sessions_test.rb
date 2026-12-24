# 自動テスト。主な確認項目は「管理者入口からログイン画面または管理メニューを開ける」「管理者はログインしてログアウトできる」「誤ったパスワードでは管理者ログインできない」。
require "test_helper"

class AdminSessionsTest < ActionDispatch::IntegrationTest
  setup do
    @password = "admin-test-password"
    @admin = Admin.create!(
      email: "admin-test@example.com",
      password: @password
    )
  end

  test "管理者入口からログイン画面または管理メニューを開ける" do
    get "/admin"
    assert_response :found
    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "form[action=?]", admin_login_path, count: 1

    post admin_login_path, params: { email: @admin.email, password: @password }

    get "/admin"
    assert_response :found
    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "a[href=?]", admin_users_path, text: "会員一覧"
    assert_select "form[action=?]", admin_login_path, count: 0

    get admin_users_path
    assert_select "a[href=?]", admin_login_path, text: "管理者画面に戻る"
  end

  test "管理者はログインしてログアウトできる" do
    post admin_login_path, params: {
      email: @admin.email,
      password: @password
    }

    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "p", text: "#{@admin.email} でログイン中です。"

    delete admin_logout_path

    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "form[action='#{admin_login_path}']", count: 1
  end

  test "誤ったパスワードでは管理者ログインできない" do
    post admin_login_path, params: {
      email: @admin.email,
      password: "wrong-password"
    }

    assert_response 422
    assert_select "p[role='alert']", text: "メールアドレスまたはパスワードが違います。"

    get admin_login_path
    assert_select "form[action='#{admin_login_path}']", count: 1
  end
end

require "test_helper"

class AdminSessionsTest < ActionDispatch::IntegrationTest
  setup do
    @password = "admin-test-password"
    @admin = Admin.create!(
      email: "admin-test@example.com",
      password: @password
    )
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

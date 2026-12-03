require "test_helper"

class AdminUserSuspensionsTest < ActionDispatch::IntegrationTest
  setup do
    @member = users(:one)
    @member_credentials = {
      email_address: @member.email_address,
      password: "password"
    }
  end

  test "管理者は会員を利用停止にできる" do
    admin_password = "admin-test-password"
    admin = Admin.create!(
      email: "admin-suspension-test@example.com",
      password: admin_password
    )

    post admin_login_path, params: {
      email: admin.email,
      password: admin_password
    }
    assert_redirected_to admin_login_path

    patch admin_user_path(@member)

    assert_redirected_to admin_user_path(@member)
    assert_not @member.reload.is_active?
    follow_redirect!
    assert_select "dd", text: "利用停止"
  end

  test "停止された会員はログイン状態を継続できず再ログインもできない" do
    post session_path, params: @member_credentials
    get users_path
    assert_response :success

    @member.update!(is_active: false)

    get users_path
        assert_redirected_to new_session_path


    assert_no_difference -> { Session.where(user_id: @member.id).count } do
      post session_path, params: @member_credentials
    end

    get users_path
        assert_redirected_to new_session_path
  end

  test "一般会員は管理者用の会員一覧を開けず他の会員を停止できない" do
    other_member = users(:two)
    post session_path, params: @member_credentials

    get users_path
    assert_response :success

    get admin_users_path
    assert_redirected_to admin_login_path

    patch admin_user_path(other_member)
    assert_redirected_to admin_login_path
    assert other_member.reload.is_active?
  end
end

# 自動テスト。主な確認項目は「管理者は会員を利用停止にできる」「管理者が利用停止を解除すると会員はログインし直せる」「停止された会員はログイン状態を継続できず再ログインもできない」。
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
    sign_in_as_admin
    assert_redirected_to admin_login_path

    patch admin_user_path(@member)

    assert_redirected_to admin_user_path(@member)
    assert_not @member.reload.is_active?
    follow_redirect!
    assert_select "dd", text: "利用停止"
  end

  test "管理者が利用停止を解除すると会員はログインし直せる" do
    member_browser = open_session
    member_browser.post session_path, params: @member_credentials
    member_browser.get users_path
    member_browser.assert_response :success

    sign_in_as_admin
    patch admin_user_path(@member)
    follow_redirect!
    assert_select "dd", text: "利用停止"
    assert_select "form[action=?] button", reactivate_admin_user_path(@member), text: "利用停止を解除する"

    patch reactivate_admin_user_path(@member)
    assert_response :see_other
    assert_redirected_to admin_user_path(@member)
    assert @member.reload.is_active?
    follow_redirect!
    assert_select "[role=status]", text: "会員の利用停止を解除しました。"
    assert_select "dd", text: "利用中"
    assert_select "form[action=?] button", admin_user_path(@member), text: "利用停止にする"
    assert_select "form[action=?]", reactivate_admin_user_path(@member), count: 0

    member_browser.get users_path
    member_browser.assert_redirected_to new_session_path
    member_browser.post session_path, params: @member_credentials
    member_browser.get users_path
    member_browser.assert_response :success

    assert_no_difference -> { @member.sessions.count } do
      patch reactivate_admin_user_path(@member)
    end
    member_browser.get users_path
    member_browser.assert_response :success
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

  test "一般会員は管理者用の会員一覧を開けず他の会員の利用状態を変更できない" do
    other_member = users(:two)
    post session_path, params: @member_credentials

    get users_path
    assert_response :success

    get admin_users_path
    assert_redirected_to admin_login_path

    patch admin_user_path(other_member)
    assert_redirected_to admin_login_path
    assert other_member.reload.is_active?

    other_member.update!(is_active: false)
    patch reactivate_admin_user_path(other_member)
    assert_redirected_to admin_login_path
    assert_not other_member.reload.is_active?
  end

  private

  def sign_in_as_admin
    password = "admin-test-password"
    admin = Admin.create!(email: "admin-suspension-test@example.com", password: password)
    post admin_login_path, params: { email: admin.email, password: password }
  end
end

# 自動テスト。主な確認項目は「管理者はグループを一覧表示して削除できる」「一般会員は管理者用の一覧を開けず削除もできない」「未ログインでは管理者用の一覧を開けず削除もできない」。
require "test_helper"

class AdminGroupsTest < ActionDispatch::IntegrationTest
  setup do
    @creator = users(:one)
    @group = Group.create!(
      creator: @creator,
      name: "削除確認用のグループ",
      description: "管理者による削除テスト"
    )
  end

  test "管理者はグループを一覧表示して削除できる" do
    admin_password = "admin-test-password"
    admin = Admin.create!(
      email: "admin-groups-test@example.com",
      password: admin_password
    )
    other_group = Group.create!(
      creator: @creator,
      name: "残すグループ",
      description: "削除後も残ることを確認する"
    )
    membership = @group.group_members.find_by!(user: @creator)

    post admin_login_path, params: { email: admin.email, password: admin_password }
    assert_redirected_to admin_login_path
    follow_redirect!
    assert_select "a[href='#{admin_groups_path}']", text: "グループ管理"

    get admin_groups_path
    assert_response :success
    assert_select "td", text: @group.name
    assert_select "td", text: @group.description
    assert_select "td", text: @creator.name

    assert_difference "Group.count", -1 do
      delete admin_group_path(@group)
    end

    assert_redirected_to admin_groups_path
    assert_not Group.exists?(@group.id)
    assert_not GroupMember.exists?(membership.id)
    assert Group.exists?(other_group.id)
    assert User.exists?(@creator.id)
  end

  test "一般会員は管理者用の一覧を開けず削除もできない" do
    post session_path, params: {
      email_address: @creator.email_address,
      password: "password"
    }

    get groups_path
    assert_response :success

    assert_admin_access_required
  end

  test "未ログインでは管理者用の一覧を開けず削除もできない" do
    assert_admin_access_required
  end

  private

  def assert_admin_access_required
    get admin_groups_path
    assert_redirected_to admin_login_path

    assert_no_difference "Group.count" do
      delete admin_group_path(@group)
    end

    assert_redirected_to admin_login_path
    assert Group.exists?(@group.id)
  end
end

# 自動テスト。主な確認項目は「会員がグループを作成すると本人が作成者になる」「グループを名前で検索して詳細を開ける」「ゲストはグループを閲覧できるが作成できない」。
require "test_helper"

class GroupsTest < ActionDispatch::IntegrationTest
  setup do
    @member = users(:one)
  end

  test "会員がグループを作成すると本人が作成者になる" do
    sign_in_as_member

    assert_difference "Group.count", 1 do
      post groups_path, params: {
        group: { name: "攻略の会", description: "攻略情報を共有します" }
      }
    end

    assert_redirected_to groups_path
    group = Group.find_by!(name: "攻略の会")
    assert_equal @member.id, group.creator_id
  end

  test "グループを名前で検索して詳細を開ける" do
    sign_in_as_member

    group = Group.create!(
      creator: @member, name: "攻略の会", description: "攻略情報を共有します"
    )
    other_group = Group.create!(
      creator: @member, name: "音楽の会", description: "ゲーム音楽を語ります"
    )

    get groups_path, params: { q: "攻略" }
    assert_response :success
    assert_select "article.card", count: 1 do
      assert_select "a[href='#{group_path(group)}']", text: group.name
      assert_select "span", text: "参加中"
    end
    assert_select "a[href='#{group_path(other_group)}']", count: 0

    get group_path(group)
    assert_response :success
    assert_select "h1", text: group.name
    assert_select "p", text: group.description

    get groups_path, params: { q: "見つからない名前" }
    assert_select "p", text: "条件に一致するグループがありません。"
  end

  test "ゲストはグループを閲覧できるが作成できない" do
    post guest_session_path

    get groups_path
    assert_response :success
    assert_select "form[method='post'][action='#{groups_path}']", count: 0

    assert_no_difference "Group.count" do
      post groups_path, params: {
        group: { name: "ゲストの会", description: "作成制限の確認用です" }
      }
    end

    assert_redirected_to groups_path
  end

  private

  def sign_in_as_member
    post session_path, params: {
      email_address: @member.email_address,
      password: "password"
    }
  end
end

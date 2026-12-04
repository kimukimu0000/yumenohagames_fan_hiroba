require "test_helper"

class GroupMembershipsTest < ActionDispatch::IntegrationTest
  setup do
    @creator = users(:one)
    @applicant = users(:two)
    @group = Group.create!(
      creator: @creator,
      name: "攻略の会",
      description: "攻略情報を共有します"
    )
  end

  test "グループの作成者は最初から承認済みになる" do
    membership = @group.group_members.find_by!(user: @creator)

    assert_predicate membership, :approved?
  end

  test "会員は参加申請でき、同じ申請を送り直しても1件のまま" do
    sign_in_as(@applicant)

    assert_difference "GroupMember.count", 1 do
      post group_group_members_path(@group)
    end

    assert_redirected_to group_path(@group)
    membership = @group.group_members.find_by!(user: @applicant)
    assert_predicate membership, :pending?

    assert_no_difference "GroupMember.count" do
      post group_group_members_path(@group)
    end

    follow_redirect!
    assert_select "p", text: "承認待ち"
  end

  test "作成者は申請を承認でき、処理済みの申請は上書きされない" do
    membership = create_pending_membership
    sign_in_as(@creator)

    get group_path(@group)
    assert_select "h2", text: "参加申請一覧"

    patch group_group_member_path(@group, membership), params: { status: "approved" }
    assert_redirected_to group_path(@group)
    assert_predicate membership.reload, :approved?

    patch group_group_member_path(@group, membership), params: { status: "rejected" }
    assert_predicate membership.reload, :approved?
  end

  test "作成者は申請を拒否できる" do
    membership = create_pending_membership
    sign_in_as(@creator)

    patch group_group_member_path(@group, membership), params: { status: "rejected" }

    assert_redirected_to group_path(@group)
    assert_predicate membership.reload, :rejected?
  end

  test "作成者以外には申請一覧が表示されず、承認もできない" do
    membership = create_pending_membership
    sign_in_as(@applicant)

    get group_path(@group)
    assert_response :success
    assert_select "h2", text: "参加申請一覧", count: 0

    patch group_group_member_path(@group, membership), params: { status: "approved" }
    assert_response :forbidden
    assert_predicate membership.reload, :pending?
  end

  test "ゲストは参加申請できない" do
    post guest_session_path

    assert_no_difference "GroupMember.count" do
      post group_group_members_path(@group)
    end

    assert_redirected_to group_path(@group)
  end

  private

  def create_pending_membership
    @group.group_members.create!(user: @applicant)
  end

  def sign_in_as(user)
    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }
  end
end

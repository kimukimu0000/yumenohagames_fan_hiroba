# 自動テスト。主な確認項目は「グループの作成者は最初から承認済みになる」「会員は参加申請でき、同じ申請を送り直しても1件のまま」「作成者は申請を承認でき、処理済みの申請は上書きされない」。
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

  test "承認済みのメンバーにだけグループのメンバー投稿欄が表示される" do
    membership = create_pending_membership
    creator_post = @creator.posts.create!(title: "作成者の攻略", body: "攻略のヒント")
    applicant_post = @applicant.posts.create!(title: "申請者の攻略", body: "ボスのヒント")
    outsider = User.create!(
      name: "別のプレイヤー",
      email_address: "other-player@example.com",
      password: "password",
      password_confirmation: "password"
    )
    outsider_post = outsider.posts.create!(title: "グループ外の投稿", body: "別の話題")

    sign_in_as(@applicant)
    get group_path(@group)
    assert_select "#member-posts-heading + p", text: "承認済みのメンバーが閲覧できます。"
    assert_select "section[aria-labelledby=member-posts-heading] article", count: 0

    sign_in_as(@creator)
    get group_path(@group)
    assert_select "h3 a[href=?]", post_path(creator_post)
    assert_select "h3 a[href=?]", post_path(applicant_post), count: 0

    patch group_group_member_path(@group, membership), params: { status: "approved" }
    sign_in_as(@applicant)
    get group_path(@group)
    assert_select "h3 a[href=?]", post_path(creator_post)
    assert_select "h3 a[href=?]", post_path(applicant_post)
    assert_select "h3 a[href=?]", post_path(outsider_post), count: 0

    sign_in_as(outsider)
    get group_path(@group)
    assert_select "section[aria-labelledby=member-posts-heading] article", count: 0

    @group.group_members.create!(user: outsider, status: :rejected)
    get group_path(@group)
    assert_select "section[aria-labelledby=member-posts-heading] article", count: 0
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

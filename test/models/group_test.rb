require "test_helper"

class GroupTest < ActiveSupport::TestCase
  test "作成者が退会してもグループは残る" do
    creator = users(:one)
    group = Group.create!(creator: creator, name: "攻略の会", description: "テスト用グループ")

    creator.destroy!

    assert_nil group.reload.creator_id
  end

  test "作成者がいないグループは新規作成できない" do
    group = Group.new(name: "攻略の会", description: "テスト用グループ")

    assert_not group.save
    assert group.errors[:creator].present?
  end
end

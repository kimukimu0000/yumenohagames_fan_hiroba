# 自動テスト。主な確認項目は「名前の一部で検索し一致しない会員は含めない」「空の検索条件では全会員を返す」「LIKEの特殊文字は名前に含まれる文字として検索する」。
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "名前の一部で検索し一致しない会員は含めない" do
    assert_equal [ users(:two) ], User.search_by_name("Second").to_a
    assert_empty User.search_by_name("存在しない名前")
  end

  test "空の検索条件では全会員を返す" do
    [ nil, "", "  " ].each do |keyword|
      assert_equal User.order(:id).pluck(:id), User.search_by_name(keyword).order(:id).pluck(:id)
    end
  end

  test "LIKEの特殊文字は名前に含まれる文字として検索する" do
    special_user = User.create!(
      name: "記号%_!のユーザー", email_address: "symbols@example.com",
      password: "password", password_confirmation: "password"
    )

    [ "%", "_", "!", "%_!" ].each do |keyword|
      assert_equal [ special_user ], User.search_by_name(keyword).to_a
    end
  end
end

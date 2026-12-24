# 自動テスト。主な確認項目は「検索結果のカードから投稿者と投稿詳細を開け、本文の冒頭を読める」。
require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  test "検索結果のカードから投稿者と投稿詳細を開け、本文の冒頭を読める" do
    post session_path, params: {
      email_address: users(:one).email_address,
      password: "password"
    }

    entry = posts(:two)
    entry.update!(body: "攻略メモ\n<b>序盤</b> #{"あ" * 140} 最後の一文")

    get posts_path, params: { keyword: "攻略メモ" }

    assert_response :success
    assert_select "article.card", count: 1 do
      assert_select "a[href=?]", user_path(entry.user), text: entry.user.name
      assert_select "h2 a[href=?]", post_path(entry), text: entry.title
      assert_select "p", text: /\A攻略メモ <b>序盤<\/b> あ+…\z/
      assert_select "b", count: 0
    end
  end
end

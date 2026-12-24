# 自動テスト。主な確認項目は「未ログインではユーザー検索を表示できない」「一覧には登録会員の詳細リンクだけを表示し非公開情報やゲストを含めない」「名前を部分一致で検索し前後の空白を除く」。
require "test_helper"

class UserSearchTest < ActionDispatch::IntegrationTest
  setup do
    @viewer = users(:one)
    @author = users(:two)
    @guest = User.guest_account
    post session_path, params: { email_address: @viewer.email_address, password: "password" }
  end

  test "未ログインではユーザー検索を表示できない" do
    delete session_path
    get users_path

    assert_redirected_to new_session_path
  end

  test "一覧には登録会員の詳細リンクだけを表示し非公開情報やゲストを含めない" do
    get users_path

    assert_response :success
    assert_select "nav a[href=?]", users_path, text: "ユーザー検索"
    [ @viewer, @author ].each do |user|
      assert_select "article a[href=?]", user_path(user), text: user.name
      assert_not_includes response.body, user.email_address
      assert_not_includes response.body, user.password_digest
    end
    assert_select "article", count: 2
    assert_select "article a[href=?]", user_path(@guest), count: 0
    assert_select "a[href=?]", edit_mypage_path, count: 0
  end

  test "名前を部分一致で検索し前後の空白を除く" do
    get users_path, params: { keyword: "  Second  " }

    assert_response :success
    assert_select "input[name='keyword'][value=?]", "Second"
    assert_select "article a[href=?]", user_path(@author), text: @author.name
    assert_select "article a[href=?]", user_path(@viewer), count: 0

    get user_path(@author)
    assert_response :success
    assert_select "h2", @author.name
    assert_select "main a[href=?]", users_path, text: "ユーザー一覧に戻る"
    assert_select "article a[href=?]", post_path(posts(:two))
  end

  test "該当者がいない検索と検索解除で全会員に戻る" do
    get users_path, params: { keyword: "seed-no-match-20261201" }

    assert_response :success
    assert_select "p", "条件に一致するユーザーがいません。"
    assert_select "article", count: 0
    assert_select "a[href=?]", users_path, text: "検索を解除"

    get users_path
    assert_response :success
    assert_select "article", count: 2
  end

  test "空白だけの検索では登録会員を一覧表示する" do
    get users_path, params: { keyword: "  " }

    assert_response :success
    assert_select "input[name='keyword'][value='']"
    assert_select "article", count: 2
  end

  test "メールアドレスを入力しても名前に含まれなければ一致しない" do
    get users_path, params: { keyword: @author.email_address }

    assert_response :success
    assert_select "article", count: 0
  end

  test "検索語のHTMLは文字として表示する" do
    keyword = "<script>alert(1)</script>"
    get users_path, params: { keyword: keyword }

    assert_response :success
    assert_select "input[name='keyword'][value=?]", keyword
    assert_not_includes response.body, keyword
  end

  test "ゲストからも登録会員を検索できる" do
    delete session_path
    post guest_session_path
    get users_path, params: { keyword: "Second" }

    assert_response :success
    assert_select "article a[href=?]", user_path(@author), text: @author.name
    assert_select "article a[href=?]", user_path(@guest), count: 0
  end
end

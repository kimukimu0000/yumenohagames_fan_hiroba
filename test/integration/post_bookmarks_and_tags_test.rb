# 自動テスト。主な確認項目は「投稿一覧と詳細で保存件数と保存状態が一致する」「保存一覧には自分が保存した投稿だけが並び、その場で解除できる」「未ログインとゲストは保存機能を使えない」。
require "test_helper"

class PostBookmarksAndTagsTest < ActionDispatch::IntegrationTest
  test "投稿一覧と詳細で保存件数と保存状態が一致する" do
    sign_in users(:one)
    entry = posts(:two)
    list_context = { return_to: "posts", keyword: entry.title }

    assert_difference "Bookmark.count", 1 do
      post post_bookmark_path(entry, list_context)
    end
    assert_redirected_to posts_path(keyword: entry.title)
    follow_redirect!
    assert_select "button", text: "保存を解除"
    assert_select "span", text: "保存数 1"

    assert_no_difference "Bookmark.count" do
      post post_bookmark_path(entry)
    end
    assert_redirected_to post_path(entry)
    follow_redirect!
    assert_select "button", text: "保存を解除"
    assert_select "span", text: "保存数 1"

    assert_difference "Bookmark.count", -1 do
      delete post_bookmark_path(entry)
    end
    follow_redirect!
    assert_select "button", text: "保存する"
    assert_select "span", text: "保存数 0"
  end

  test "保存一覧には自分が保存した投稿だけが並び、その場で解除できる" do
    member = users(:one)
    own_bookmark = member.bookmarks.create!(post: posts(:two))
    other_bookmark = users(:two).bookmarks.create!(post: posts(:one))
    sign_in member

    get saved_posts_path
    assert_response :success
    assert_select "nav a[href=?]", saved_posts_path, text: "保存した投稿"
    assert_select "article.card", count: 1 do
      assert_select "h2 a[href=?]", post_path(own_bookmark.post)
    end

    assert_no_difference "Bookmark.count" do
      delete post_bookmark_path(other_bookmark.post)
    end
    delete post_bookmark_path(own_bookmark.post, return_to: "saved")
    assert_redirected_to saved_posts_path
    follow_redirect!
    assert_select "p", text: "まだ保存した投稿がありません。"
    assert Bookmark.exists?(other_bookmark.id)
  end

  test "未ログインとゲストは保存機能を使えない" do
    entry = posts(:two)
    get saved_posts_path
    assert_redirected_to new_session_path
    assert_no_difference "Bookmark.count" do
      post post_bookmark_path(entry)
    end
    assert_redirected_to new_session_path

    post guest_session_path
    get post_path(entry)
    assert_response :success
    assert_select "nav a[href=?]", saved_posts_path, count: 0
    assert_select "form[action=?]", post_bookmark_path(entry), count: 0
    assert_no_difference "Bookmark.count" do
      post post_bookmark_path(entry)
    end
    assert_response :forbidden
    delete post_bookmark_path(entry)
    assert_response :forbidden
    get saved_posts_path
    assert_response :forbidden
  end

  test "投稿時に複数のタグを登録でき、タグとキーワードを組み合わせて検索できる" do
    member = users(:one)
    sign_in member
    posts(:two).update!(tag_list: "攻略メモ")
    posts(:one).update!(tag_list: "攻略")

    post posts_path, params: { post: { title: "海辺の冒険", body: "港の入り口", tag_list: "攻略、SF, sf，攻略" } }
    entry = member.posts.find_by!(title: "海辺の冒険")
    assert_redirected_to post_path(entry)
    assert_equal %w[SF 攻略], entry.tags.pluck(:name).sort
    follow_redirect!
    assert_select "a[href=?]", posts_path(tag: "攻略"), text: "攻略"

    get posts_path, params: { tag: "攻略" }
    assert_select "article.card", count: 2
    assert_select "h2 a[href=?]", post_path(entry)
    assert_select "h2 a[href=?]", post_path(posts(:one))
    assert_select "input[name=tag][value=?]", "攻略"

    get posts_path, params: { tag: "攻略", keyword: "海辺" }
    assert_select "article.card", count: 1 do
      assert_select "h2 a[href=?]", post_path(entry)
      assert_select "a[href=?]", posts_path(tag: "SF"), text: "SF"
    end
  end

  test "タグの変更と全解除ができ、入力エラーでは保存済みのタグが残る" do
    entry = posts(:one)
    entry.update!(tag_list: "攻略")
    sign_in entry.user

    patch post_path(entry), params: { post: { tag_list: "あ" * 256 } }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /タグは1つにつき/
    assert_equal [ "攻略" ], entry.tags.reload.pluck(:name)

    patch post_path(entry), params: { post: { tag_list: "感想" } }
    assert_redirected_to post_path(entry)
    assert_equal [ "感想" ], entry.tags.reload.pluck(:name)

    patch post_path(entry), params: { post: { tag_list: "" } }
    assert_redirected_to post_path(entry)
    assert_empty entry.tags.reload
  end

  test "投稿が削除されたら保存とタグの紐づけも消える" do
    entry = posts(:one)
    entry.update!(tag_list: "感想")
    users(:two).bookmarks.create!(post: entry)
    sign_in entry.user

    assert_difference [ "Bookmark.count", "PostTagging.count" ], -1 do
      delete post_path(entry)
    end
    assert_redirected_to posts_path
  end

  private

  def sign_in(member)
    post session_path, params: { email_address: member.email_address, password: "password" }
  end
end

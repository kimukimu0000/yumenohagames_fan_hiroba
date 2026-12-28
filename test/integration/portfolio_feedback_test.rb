# 指摘に対応した日本時間・日本語エラー・ページ切替と、既存の絞り込みや保存操作の組み合わせを検証する。
require "test_helper"

class PortfolioFeedbackTest < ActionDispatch::IntegrationTest
  setup do
    @member = users(:one)
    @game = Game.create!(title: "ページ切替の作品", slug: "pagination-test")
    post session_path, params: { email_address: @member.email_address, password: "password" }
  end

  test "投稿一覧と詳細の日時は日付をまたぐUTC時刻を日本時間で表示する" do
    entry = @member.posts.create!(
      title: "日時の確認", body: "本文", created_at: Time.utc(2026, 12, 27, 23, 15)
    )

    [ posts_path, post_path(entry) ].each do |path|
      get path
      assert_response :success
      assert_select "time[datetime=?]", entry.created_at.iso8601, text: "2026年12月28日 08:15"
    end
    assert_equal "Tokyo", Rails.application.config.time_zone
  end

  test "投稿フォームの必須項目エラーは日本語になる" do
    assert_no_difference "Post.count" do
      post posts_path, params: { post: { title: "", body: "" } }
    end
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", text: "タイトルを入力してください"
    assert_select "[role=alert] li", text: "本文を入力してください"
    assert_equal "メールアドレス", User.human_attribute_name(:email_address)
  end

  test "作品とキーワードとタグを保って20件ずつ表示し保存後は同じページへ戻る" do
    entries = create_entries
    @member.posts.create!(title: "攻略対象外", body: "本文", game: @game, tag_list: "感想")
    filters = { game: @game.slug, keyword: "攻略", tag: "攻略" }

    get posts_path(filters)
    assert_response :success
    assert_select "article.card", count: 20
    assert_select "a[rel=next][href=?]", posts_path(filters.merge(page: 2))
    assert_select "a[rel=prev]", count: 0

    get posts_path(filters.merge(page: 2))
    assert_select "article.card", count: 1
    assert_select "article h2 a[href=?]", post_path(entries.first)
    assert_select "a[rel=prev][href=?]", posts_path(filters.merge(page: 1))
    assert_select "a[rel=next]", count: 0
    bookmark_context = filters.merge(page: 2, return_to: "posts")
    assert_select "form[action=?]", post_bookmark_path(entries.first, bookmark_context)

    post post_bookmark_path(entries.first, bookmark_context)
    assert_redirected_to posts_path(filters.merge(page: 2))
    assert @member.bookmarked_posts.exists?(entries.first.id)
  end

  test "不正または範囲外のページ番号でも表示できる" do
    entries = create_entries
    [ "-1", "abc" ].each do |page|
      get posts_path(game: @game.slug, page: page)
      assert_response :success
      assert_select "article.card", count: 20
    end
    get posts_path(game: @game.slug, page: "999999999999999999")
    assert_response :success
    assert_select "article.card", count: 1
    assert_select "article h2 a[href=?]", post_path(entries.first)
  end

  test "保存一覧も20件ずつ表示し解除後のページを引き継ぐ" do
    entries = create_entries
    entries.each { |entry| @member.bookmarks.create!(post: entry) }
    get saved_posts_path(page: 2)
    assert_response :success
    assert_select "article.card", count: 1
    assert_select "a[rel=prev][href=?]", saved_posts_path(page: 1)
    context = { return_to: "saved", page: 2 }
    assert_select "form[action=?]", post_bookmark_path(entries.first, context)
    delete post_bookmark_path(entries.first, context)
    assert_redirected_to saved_posts_path(page: 2)
    follow_redirect!
    assert_response :success
    assert_select "article.card", count: 20
    assert_select "nav[aria-label='投稿一覧のページ切替']", count: 0
  end

  private

  def create_entries
    # 同じ作成日時でもidを併用した並び順で、前後のページに投稿が重複しないことを確認する。
    21.times.map do |index|
      @member.posts.create!(
        title: "攻略#{index}", body: "本文", game: @game, tag_list: "攻略",
        created_at: Time.utc(2026, 12, 27, 12, 0)
      )
    end
  end
end

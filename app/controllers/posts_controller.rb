# 投稿の一覧・詳細・作成・編集・削除と画像配信。モデルの検証と組み合わせて投稿を保存する。
class PostsController < ApplicationController
  # 一度に表示する投稿数。DBから取得する件数と、画面のカード数の両方を抑える。
  POSTS_PER_PAGE = 20

  # newはプレビュー用に許可し、保存・編集・削除・保存一覧はゲストをサーバー側で制限する。
  before_action :require_member, only: %i[saved create edit update destroy]
  before_action :set_owned_post, only: %i[edit update destroy]
  before_action :set_selected_game, only: %i[index new]
  before_action :load_game_options, only: %i[new create edit update]

  # ゲーム・キーワード・タグの条件を組み合わせ、一覧カードに必要なデータを読み込む。
  def index
    @keyword = params[:keyword].to_s.strip
    @tag = params[:tag].to_s.squish

    scope = @game ? @game.posts : Post.all
    load_post_cards(scope.search(@keyword).tagged_with(@tag).order(created_at: :desc, id: :desc))
  end

  # Current.userに紐づく保存投稿だけを、保存した順の新しいものから取得する。
  def saved
    load_post_cards(Current.user.bookmarked_posts.order(Bookmark.arel_table[:id].desc))
  end

  # 関連ゲームを初期選択した、未保存のPostをフォーム用に用意する。ゲストもプレビューできる。
  def new
    @post = Current.user.posts.build(game: @game)
  end

  # 投稿者をCurrent.userに固定する。assign_post_attributesで入力・画像を取り込み、モデル検証後に保存する。
  def create
    @post = Current.user.posts.build
    assign_post_attributes

    if @post.save
      redirect_to post_path(@post),
                  notice: "投稿しました。",
                  status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  # 本文・タグ・保存状態・コメントなど、詳細テンプレートが使う変数を用意する。
  def show
    @post = Post.includes(:tags).find(params[:id])
    @bookmark_count = @post.bookmarks.count
    @bookmarked = Current.user.bookmarks.exists?(post_id: @post.id)
    @comment = @post.comments.build
    @comments = @post.comments.includes(:user).order(created_at: :asc)
  end

  # その投稿に添付された画像だけを返す。一般会員・ゲストとも先に認証処理を通る。
  def image
    attachments = Post.find(params[:id]).images_attachments.order(:id)
    attachment = params[:attachment_id].present? ? attachments.find(params[:attachment_id]) : attachments.first
    blob = attachment&.blob
    return head :not_found unless blob

    no_store
    send_data blob.download, type: blob.content_type, filename: blob.filename.to_s, disposition: "inline"
  rescue ActiveStorage::FileNotFoundError
    head :not_found
  end

  # before_actionで取得した本人の投稿を編集画面に渡す。
  def edit
  end

  # 同じ投稿への更新が重ならないようロックして、画像の残し方と入力内容をまとめて保存する。
  def update
    saved = @post.with_lock do
      assign_post_attributes
      @post.save
    end

    if saved
      redirect_to post_path(@post),
                  notice: "投稿を更新しました。",
                  status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # Postの関連定義に従ってコメント・保存・タグ付け・添付画像の関連も削除する。
  def destroy
    @post.destroy!

    redirect_to posts_path,
                notice: "投稿を削除しました。",
                status: :see_other
  end

  private

  # URLのgameにはslugを受け取り、対応する作品が存在する場合に一覧や新規画面へ渡す。
  def set_selected_game
    slug = params.permit(:game)[:game]
    @game = Game.find_by!(slug: slug) if slug.present?
  end

  # フォームの関連ゲーム選択肢を、タイトル順で取得する。
  def load_game_options
    @games = Game.order(:title)
  end

  # 投稿者・タグを事前取得し、保存数は投稿単位で一括集計して一覧表示時のDB問い合わせを抑える。
  def load_post_cards(scope)
    # 検索済みの件数から総ページ数を求める。空・不正・範囲外のページ番号も有効な範囲に収める。
    @total_pages = [ (scope.count + POSTS_PER_PAGE - 1) / POSTS_PER_PAGE, 1 ].max
    @page = params[:page].to_s.to_i.clamp(1, @total_pages)
    # to_aの前にLIMIT/OFFSETを付け、全投稿をRubyのメモリへ読み込むことを防ぐ。
    @posts = scope.limit(POSTS_PER_PAGE).offset((@page - 1) * POSTS_PER_PAGE).preload(:user, :tags).to_a
    post_ids = @posts.map(&:id)
    @bookmark_counts = Bookmark.where(post_id: post_ids).group(:post_id).count
    @bookmarked_post_ids = Current.user.bookmarks.where(post_id: post_ids).pluck(:post_id).to_set
  end

  # ログイン会員の投稿の中から探すため、他人の投稿IDでは編集・削除の対象が見つからない。
  def set_owned_post
    @post = Current.user.posts.find(params[:id])
  end

  # 許可した入力だけを受け取る。削除指定のない保存済み画像に、新しく選んだ画像を足して置き換える。
  def assign_post_attributes
    attributes = params.require(:post).permit(:title, :body, :game_id, :tag_list, images: [], remove_image_ids: [])
    uploads = Array(attributes.delete(:images)).grep(ActionDispatch::Http::UploadedFile)
    remove_ids = Array(attributes.delete(:remove_image_ids))
    @post.assign_attributes(attributes)

    return if uploads.empty? && remove_ids.empty?

    # チェックされた削除IDを除き、既存の画像を残す。
    retained_blobs = @post.images_attachments
      .includes(:blob)
      .reject { |attachment| remove_ids.include?(attachment.id.to_s) }
      .map(&:blob)
    # ブラウザの申告だけに頼らずファイル内容からMIMEタイプを推定する。
    new_images = uploads.map do |upload|
      {
        io: upload.tempfile,
        filename: upload.original_filename,
        content_type: Marcel::MimeType.for(upload.tempfile),
        identify: false
      }
    end
    @post.images = retained_blobs + new_images
  end
end

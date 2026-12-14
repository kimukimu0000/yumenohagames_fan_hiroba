class PostsController < ApplicationController
  before_action :require_member, only: %i[saved new create edit update destroy]
  before_action :set_owned_post, only: %i[edit update destroy]
  before_action :set_selected_game, only: %i[index new]
  before_action :load_game_options, only: %i[new create edit update]

  def index
    @keyword = params[:keyword].to_s.strip
    @tag = params[:tag].to_s.squish

    scope = @game ? @game.posts : Post.all
    load_post_cards(scope.search(@keyword).tagged_with(@tag).order(created_at: :desc))
  end

  def saved
    load_post_cards(Current.user.bookmarked_posts.order(Bookmark.arel_table[:id].desc))
  end

  def new
    @post = Current.user.posts.build(game: @game)
  end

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

  def show
    @post = Post.includes(:tags).find(params[:id])
    @bookmark_count = @post.bookmarks.count
    @bookmarked = Current.user.bookmarks.exists?(post_id: @post.id)
    @comment = @post.comments.build
    @comments = @post.comments.includes(:user).order(created_at: :asc)
  end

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

  def edit
  end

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

  def destroy
    @post.destroy!

    redirect_to posts_path,
                notice: "投稿を削除しました。",
                status: :see_other
  end

  private

  def set_selected_game
    slug = params.permit(:game)[:game]
    @game = Game.find_by!(slug: slug) if slug.present?
  end

  def load_game_options
    @games = Game.order(:title)
  end

  def load_post_cards(scope)
    @posts = scope.preload(:user, :tags).to_a
    post_ids = @posts.map(&:id)
    @bookmark_counts = Bookmark.where(post_id: post_ids).group(:post_id).count
    @bookmarked_post_ids = Current.user.bookmarks.where(post_id: post_ids).pluck(:post_id).to_set
  end

  def set_owned_post
    @post = Current.user.posts.find(params[:id])
  end

  def assign_post_attributes
    attributes = params.require(:post).permit(:title, :body, :game_id, :tag_list, images: [], remove_image_ids: [])
    uploads = Array(attributes.delete(:images)).grep(ActionDispatch::Http::UploadedFile)
    remove_ids = Array(attributes.delete(:remove_image_ids))
    @post.assign_attributes(attributes)

    return if uploads.empty? && remove_ids.empty?

    retained_blobs = @post.images_attachments
      .includes(:blob)
      .reject { |attachment| remove_ids.include?(attachment.id.to_s) }
      .map(&:blob)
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

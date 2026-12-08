class PostsController < ApplicationController
  before_action :set_owned_post, only: %i[edit update destroy]

  def index
  @keyword = params[:keyword].to_s.strip

  @posts = Post.search(@keyword)
               .includes(:user)
               .order(created_at: :desc)
end

  def new
    @post = Current.user.posts.build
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
  @post = Post.find(params[:id])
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

  def set_owned_post
    @post = Current.user.posts.find(params[:id])
  end

  def assign_post_attributes
    attributes = params.require(:post).permit(:title, :body, images: [], remove_image_ids: [])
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

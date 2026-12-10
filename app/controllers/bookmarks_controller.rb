class BookmarksController < ApplicationController
  before_action :require_member
  before_action :set_post

  def create
    Current.user.bookmarks.find_or_create_by!(post: @post)
    redirect_to return_path, status: :see_other
  end

  def destroy
    Current.user.bookmarks.where(post: @post).delete_all
    redirect_to return_path, status: :see_other
  end

  private

  def require_member
    head :forbidden if Current.user.guest?
  end

  def set_post
    @post = Post.find(params[:post_id])
  end

  def return_path
    case params[:return_to]
    when "posts"
      posts_path(params.permit(:keyword, :tag, :game).to_h)
    when "saved"
      saved_posts_path
    else
      post_path(@post)
    end
  end
end

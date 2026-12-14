class Admin
  class PostsController < BaseController
    def index
      @posts = Post.includes(:user).order(created_at: :desc, id: :desc)
    end

    def destroy
      Post.find(params[:id]).destroy!

      redirect_to admin_posts_path, notice: "投稿を削除しました。", status: :see_other
    end
  end
end

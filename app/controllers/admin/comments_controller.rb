class Admin
  class CommentsController < BaseController
    def index
      @comments = Comment.includes(:user, :post).order(created_at: :desc, id: :desc)
    end

    def destroy
      comment = Comment.find(params[:id])
      comment.destroy!

      redirect_to admin_comments_path,
                  notice: "コメントを削除しました。",
                  status: :see_other
    end
  end
end

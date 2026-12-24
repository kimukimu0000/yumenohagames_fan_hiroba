# 管理者による全コメントの確認・削除。一般会員向けのCommentsControllerと異なる管理用の入口。
class Admin
  class CommentsController < BaseController
    # コメントに加えて投稿者と親投稿を事前取得し、管理一覧に表示する。
    def index
      @comments = Comment.includes(:user, :post).order(created_at: :desc, id: :desc)
    end

    # 管理者権限で対象コメントを削除して、管理一覧に戻る。
    def destroy
      comment = Comment.find(params[:id])
      comment.destroy!

      redirect_to admin_comments_path,
                  notice: "コメントを削除しました。",
                  status: :see_other
    end
  end
end

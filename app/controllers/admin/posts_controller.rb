# 管理者による全投稿の確認・削除。削除時の関連データ処理はPostの関連定義に従う。
class Admin
  class PostsController < BaseController
    # 投稿者を事前取得して、新しい投稿から管理一覧に並べる。
    def index
      @posts = Post.includes(:user).order(created_at: :desc, id: :desc)
    end

    # 投稿を削除する。Postに定義されたdependentの処理でコメント・保存・画像などの関連も処理する。
    def destroy
      Post.find(params[:id]).destroy!

      redirect_to admin_posts_path, notice: "投稿を削除しました。", status: :see_other
    end
  end
end

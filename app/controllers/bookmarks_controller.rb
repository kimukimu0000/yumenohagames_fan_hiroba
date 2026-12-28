# 一般会員の投稿保存・保存解除。処理後は元の画面と検索条件に戻す。
class BookmarksController < ApplicationController
  before_action :require_member
  before_action :set_post

  # 自分と対象投稿の保存記録を取得または作成する。
  def create
    Current.user.bookmarks.find_or_create_by!(post: @post)
    redirect_to return_path, status: :see_other
  end

  # 自分が付けた保存記録だけを解除する。
  def destroy
    Current.user.bookmarks.where(post: @post).delete_all
    redirect_to return_path, status: :see_other
  end

  private

  # 保存対象の投稿をURLのpost_idで取得する。
  def set_post
    @post = Post.find(params[:post_id])
  end

  # 操作した画面と検索条件を再構成する。入力された任意URLへのリダイレクトは行わない。
  def return_path
    case params[:return_to]
    when "posts"
      posts_path(params.permit(:keyword, :tag, :game, :page).to_h)
    when "saved"
      saved_posts_path(params.permit(:page).to_h)
    else
      post_path(@post)
    end
  end
end

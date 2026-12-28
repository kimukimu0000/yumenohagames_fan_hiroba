# 投稿に属するコメントの作成・削除。投稿者はCurrent.userから決め、一般会員による削除は自分のコメントに限定する。
class CommentsController < ApplicationController
  before_action :require_member, only: %i[create destroy]

  # 親投稿とログイン会員にコメントを紐づけて保存する。
  def create
    @post = Post.find(params[:post_id])
    @comment = @post.comments.build(comment_params)
    @comment.user = Current.user

    if @comment.save
      redirect_to post_path(@post),
                  notice: "コメントを投稿しました。",
                  status: :see_other
    else
      # 検証エラーでも投稿詳細を正しく描画できるよう、保存状態とコメント一覧を再取得する。
      @bookmark_count = @post.bookmarks.count
      @bookmarked = Current.user.bookmarks.exists?(post_id: @post.id)
      @comments = @post.comments.includes(:user).order(created_at: :asc)

      render "posts/show", status: :unprocessable_entity
    end
  end

    # 親投稿に属する自分のコメントだけを取得して削除する。
    def destroy
    @post = Post.find(params[:post_id])
    @comment = @post.comments.where(user: Current.user).find(params[:id])

    @comment.destroy!

    redirect_to post_path(@post),
                notice: "コメントを削除しました。",
                status: :see_other
  end

  private

  # コメント入力で受け付ける項目を本文に限定する。
  def comment_params
    params.require(:comment).permit(:body)
  end
end

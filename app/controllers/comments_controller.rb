class CommentsController < ApplicationController
  before_action :require_member, only: %i[create destroy]

  def create
    @post = Post.find(params[:post_id])
    @comment = @post.comments.build(comment_params)
    @comment.user = Current.user

    if @comment.save
      redirect_to post_path(@post),
                  notice: "コメントを投稿しました。",
                  status: :see_other
    else
      @comments = @post.comments.includes(:user).order(created_at: :asc)

      render "posts/show", status: :unprocessable_entity
    end
  end

    def destroy
    @post = Post.find(params[:post_id])
    @comment = @post.comments.where(user: Current.user).find(params[:id])

    @comment.destroy!

    redirect_to post_path(@post),
                notice: "コメントを削除しました。",
                status: :see_other
  end

  private

  def comment_params
    params.require(:comment).permit(:body)
  end
end

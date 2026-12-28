# Adminモデルで管理者を認証する。ログイン済みの場合は同じ画面に管理メニューを表示する。
class Admin
  class SessionsController < ApplicationController
    layout "admin"
    allow_unauthenticated_access

    # sessionの管理者IDを確認して、未ログインならフォーム、ログイン済みなら管理メニューを表示する。
    def new
      @admin = ::Admin.find_by(id: session[:admin_id])
      # 管理トップの件数はDBから集計し、ゲストを一般会員数に含めない。
      if @admin
        @overview_counts = {
          users: User.where(guest: false).count,
          games: Game.count,
          posts: Post.count,
          comments: Comment.count,
          groups: Group.count
        }
      end
    end

    # 一般会員とは別のAdminでメール・パスワードを照合し、認証成功時にsessionを作り直す。
    def create
      credentials = params.permit(:email, :password)
      admin = ::Admin.authenticate_by(
        email: credentials[:email],
        password: credentials[:password]
      )

      if admin
        reset_session
        session[:admin_id] = admin.id
        redirect_to admin_login_path, status: :see_other
      else
        @login_error = "メールアドレスまたはパスワードが違います。"
        render :new, status: 422
      end
    end

    # 管理者IDをsessionから取り除く。
    def destroy
      session.delete(:admin_id)
      redirect_to admin_login_path, status: :see_other
    end
  end
end

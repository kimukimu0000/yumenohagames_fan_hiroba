# 管理画面の共通基底。一般会員の認証に代えて、session[:admin_id]に対応する管理者の存在を確認する。
class Admin
  class BaseController < ApplicationController
    # 全管理画面で専用レイアウトを使い、メニューと見出しの位置を統一する。
    layout "admin"
    allow_unauthenticated_access
    before_action :require_admin

    private

    # session[:admin_id]と実在するAdminを照合する。確認できなければ管理者ログインへ進む。
    def require_admin
      # 認証に使った管理者をレイアウトにも渡して、アカウント表示に利用する。
      @admin = ::Admin.find_by(id: session[:admin_id])
      return if @admin

      redirect_to admin_login_path, status: :see_other
    end
  end
end

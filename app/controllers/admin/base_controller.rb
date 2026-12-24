# 管理画面の共通基底。一般会員の認証に代えて、session[:admin_id]に対応する管理者の存在を確認する。
class Admin
  class BaseController < ApplicationController
    allow_unauthenticated_access
    before_action :require_admin

    private

    # session[:admin_id]と実在するAdminを照合する。確認できなければ管理者ログインへ進む。
    def require_admin
      admin_id = session[:admin_id]
      return if admin_id && ::Admin.exists?(id: admin_id)

      redirect_to admin_login_path, status: :see_other
    end
  end
end

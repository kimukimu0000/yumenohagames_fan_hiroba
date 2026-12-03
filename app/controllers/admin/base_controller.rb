class Admin
  class BaseController < ApplicationController
    allow_unauthenticated_access
    before_action :require_admin

    private

    def require_admin
      admin_id = session[:admin_id]
      return if admin_id && ::Admin.exists?(id: admin_id)

      redirect_to admin_login_path, status: :see_other
    end
  end
end

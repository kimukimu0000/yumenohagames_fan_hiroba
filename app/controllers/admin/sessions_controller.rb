class Admin
  class SessionsController < ApplicationController
    allow_unauthenticated_access

    def new
      @admin = ::Admin.find_by(id: session[:admin_id])
    end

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

    def destroy
      session.delete(:admin_id)
      redirect_to admin_login_path, status: :see_other
    end
  end
end

class Admin
  class UsersController < BaseController
    def index
      @users = User.where(guest: false).order(:name, :id)
    end

    def show
      @user = find_member
    end

    def update
      user = find_member
      user.update!(is_active: false)

      redirect_to admin_user_path(user),
                  notice: "会員を利用停止にしました。",
                  status: :see_other
    end

    private

    def find_member
      User.where(guest: false).find(params[:id])
    end
  end
end

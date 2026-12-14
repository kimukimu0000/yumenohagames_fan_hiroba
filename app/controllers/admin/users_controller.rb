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

    def reactivate
      user = find_member

      user.with_lock do
        unless user.is_active?
          user.sessions.delete_all
          user.update!(is_active: true)
        end
      end

      redirect_to admin_user_path(user),
                  notice: "会員の利用停止を解除しました。",
                  status: :see_other
    end

    private

    def find_member
      User.where(guest: false).find(params[:id])
    end
  end
end

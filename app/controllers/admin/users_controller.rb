# ゲストを除く会員の管理。利用停止と解除の処理を持つ。
class Admin
  class UsersController < BaseController
    # ゲストを除外した会員一覧を用意する。
    def index
      @users = User.where(guest: false).order(:name, :id)
    end

    # 管理対象会員の詳細を取得する。
    def show
      @user = find_member
    end

    # 対象会員を利用停止にする。以後の一般会員認証ではis_activeが確認される。
    def update
      user = find_member
      user.update!(is_active: false)

      redirect_to admin_user_path(user),
                  notice: "会員を利用停止にしました。",
                  status: :see_other
    end

    # 停止中なら古いSessionを削除してから利用を再開する。解除後は会員に再ログインしてもらう。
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

    # 管理対象を一般会員に絞り、URLのidから探す。
    def find_member
      User.where(guest: false).find(params[:id])
    end
  end
end

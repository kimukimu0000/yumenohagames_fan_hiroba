# 共通のゲストアカウントでログインする入口。User.guest_accountで既存のゲストを再利用する。
class GuestSessionsController < ApplicationController
  allow_unauthenticated_access only: :create

  # ログイン済みならマイページへ進む。未ログインなら共有ゲストを取得してセッションを開始する。
  def create
    if authenticated?
      redirect_to mypage_path, status: :see_other
      return
    end

    user = User.guest_account

    reset_session
    start_new_session_for(user)

    redirect_to mypage_path,
                notice: "ゲストとしてログインしました。",
                status: :see_other
  end
end

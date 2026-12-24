# 一般会員のログイン・ログアウト。メールとパスワードが一致し、利用中の会員にSessionを作る。
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_url, alert: "Try again later." }

  # 一般会員のログインフォームを表示する。
  def new
  end

  # パスワードを照合した後に利用中か確認し、成功した場合にSessionを開始する。
  def create
       user = User.authenticate_by(params.permit(:email_address, :password))

    if user&.is_active?
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "Try another email address or password."
    end
  end

  # 一般会員のSessionを終了してログイン画面へ戻る。
  def destroy
    terminate_session
    redirect_to new_session_path
  end
end

# 一般会員のパスワード再設定。メール送信を予約し、再設定トークンで対象会員を確認する。
class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[ edit update ]

  # 再設定メールの送信依頼フォームを表示する。
  def new
  end

  # メールアドレスに一致する会員がいれば送信ジョブを予約する。送信の実行にはメール・ジョブ設定が必要。
  def create
    if user = User.find_by(email_address: params[:email_address])
      PasswordsMailer.reset(user).deliver_later
    end

    redirect_to new_session_path, notice: "Password reset instructions sent (if user with that email address exists)."
  end

  # トークンで確認した会員のパスワード変更画面を表示する。
  def edit
  end

  # 確認済み会員の新しいパスワードを保存する。
  def update
    if @user.update(params.permit(:password, :password_confirmation))
      redirect_to new_session_path, notice: "Password has been reset."
    else
      redirect_to edit_password_path(params[:token]), alert: "Passwords did not match."
    end
  end

  private
    # 署名と有効期限を検証して再設定トークンから会員を取得する。
    def set_user_by_token
      @user = User.find_by_password_reset_token!(params[:token])
    rescue ActiveSupport::MessageVerifier::InvalidSignature
      redirect_to new_password_path, alert: "Password reset link is invalid or has expired."
    end
end

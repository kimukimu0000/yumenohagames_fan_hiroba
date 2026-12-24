# 画面処理の共通基底。Authenticationでログインを確認し、require_memberでゲストの書き込みを制限する。
class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  # ゲストの書き込み要求には403を返す。呼び出し対象は各コントローラーのbefore_actionで指定する。
  def require_member
    head :forbidden if Current.user.guest?
  end
end

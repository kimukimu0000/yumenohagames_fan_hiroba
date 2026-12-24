# 一般会員の認証処理。署名付きCookieからSessionを復元し、Current.userを各リクエストで使えるようにする。
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    # ログイン前に開く画面を指定すると、require_authenticationの実行対象から外れる。
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    # セッションの復元を試みる。ビューからも呼び出せるようhelper_methodで公開する。
    def authenticated?
      resume_session
    end

    # 有効なセッションがなければログイン画面に案内する、一般画面の共通チェック。
    def require_authentication
      resume_session || request_authentication
    end

    # 署名付きCookieからSessionを探し、利用停止会員ならCurrent.sessionを復元しない。
    def resume_session
      saved_session = Current.session || find_session_by_cookie
      Current.session = saved_session&.user&.is_active? ? saved_session : nil
    end

    # 署名を検証したsession_idに一致するDBのSessionを探す。
    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    # アクセス中のURLを覚えてから、一般会員のログイン画面へ移動する。
    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path
    end

    # ログイン前に覚えた戻り先を取り出す。戻り先がなければトップへ進む。
    def after_authentication_url
      session.delete(:return_to_after_authenticating) || root_url
    end

    # ログイン記録をDBに作り、現在のSessionと署名付きCookieを更新する。
    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    # DBのSessionとブラウザのCookieを削除してログアウトする。
    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end
end

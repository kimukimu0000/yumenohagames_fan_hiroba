# パスワード再設定メールを組み立てる。本文はviews/passwords_mailer内のテンプレート。
class PasswordsMailer < ApplicationMailer
  # 対象会員を本文テンプレートへ渡し、宛先と件名を指定する。
  def reset(user)
    @user = user
    mail subject: "Reset your password", to: user.email_address
  end
end

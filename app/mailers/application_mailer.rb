# メール送信の共通基底。既定の差出人とメール用レイアウトを指定する。
class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"
end

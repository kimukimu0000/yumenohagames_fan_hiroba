# 一般会員のログイン記録。Cookieに記録したIDを使って、次のリクエストでも会員を識別する。
class Session < ApplicationRecord
  belongs_to :user
end

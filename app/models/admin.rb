# 一般会員とは別の管理者アカウント。has_secure_passwordでパスワードの照合を行う。
class Admin < ApplicationRecord
  has_secure_password

  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true, uniqueness: true
end

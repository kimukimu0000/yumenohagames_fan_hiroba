# 会員の関連データ・入力検証・名前検索・ゲストアカウントの取得をまとめる。
class User < ApplicationRecord
  GUEST_EMAIL = "guest@example.com".freeze

  # パスワードをダイジェストとして保存し、authenticate_byで照合できるようにする。
  has_secure_password
  has_many :sessions, dependent: :destroy
  # 退会時には会員に属する投稿も削除する。
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :bookmarks, dependent: :delete_all
  has_many :bookmarked_posts, through: :bookmarks, source: :post

  normalizes :email_address,
             with: ->(email) { email.strip.downcase }

  validates :name, presence: true

  validates :email_address,
            presence: true,
            uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :email_address,
            exclusion: {
              in: [ GUEST_EMAIL ],
              message: "はゲスト専用のため使用できません"
            },
            unless: :guest?

  validates :password,
            length: { minimum: 8 },
            allow_nil: true

  validates :password_confirmation,
            presence: true,
            on: :create

  # 空の検索語なら全件を返す。SQLのワイルドカードをエスケープして部分一致検索を作る。
  def self.search_by_name(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"
    where("name LIKE :pattern ESCAPE '!'", pattern: pattern)
  end

  # メールとguestフラグが一致する共有アカウントを再利用し、初回だけランダムなパスワードで作成する。
  def self.guest_account
    find_or_create_by!(email_address: GUEST_EMAIL, guest: true) do |user|
      user.name = "ゲストユーザー"
      user.password = SecureRandom.hex(16)
      user.password_confirmation = user.password
    end
  end
end

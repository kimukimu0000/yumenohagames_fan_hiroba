# ゲームの基本情報とカバー画像を扱う。既存の画像パスcover_imageとアップロード画像coverを使い分ける。
class Game < ApplicationRecord
  COVER_CONTENT_TYPES = %w[image/jpeg image/png image/webp].freeze
  COVER_MAX_SIZE = 5.megabytes

  has_many :posts
  has_one_attached :cover

  validates :title, :slug, presence: true
  validates :title, :genre, length: { maximum: 255 }
  validates :synopsis, length: { maximum: 10_000 }
  validates :slug, uniqueness: true
  validate :cover_limits

  private

  # アップロードしたカバー画像の形式とサイズを検証する。カバーが未添付なら処理を終了する。
  def cover_limits
    return unless cover.attached?

    if COVER_CONTENT_TYPES.exclude?(cover.content_type)
      errors.add(:base, "カバー画像はJPEG・PNG・WebPのいずれかを選んでください。")
    end

    if cover.byte_size > COVER_MAX_SIZE
      errors.add(:base, "カバー画像は5MB以内にしてください。")
    end
  end
end

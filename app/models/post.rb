class Post < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/webp].freeze
  IMAGE_MAX_SIZE = 5.megabytes
  IMAGE_MAX_COUNT = 3

  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many_attached :images

  validates :title, presence: true
  validates :body, presence: true
  validate :image_limits

  def self.search(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"

    where(
      "title LIKE :pattern ESCAPE '!' OR body LIKE :pattern ESCAPE '!'",
      pattern: pattern
    )
  end

  private

  def image_limits
    blobs = images.blobs.to_a

    if blobs.size > IMAGE_MAX_COUNT
      errors.add(:base, "画像は最大#{IMAGE_MAX_COUNT}枚まで添付できます。")
    end

    if blobs.any? { |blob| IMAGE_CONTENT_TYPES.exclude?(blob.content_type) }
      errors.add(:base, "画像はJPEG・PNG・WebPのみ添付できます。")
    end

    if blobs.any? { |blob| blob.byte_size > IMAGE_MAX_SIZE }
      errors.add(:base, "画像は1枚5MB以内にしてください。")
    end
  end
end

class Post < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/webp].freeze
  IMAGE_MAX_SIZE = 5.megabytes
  IMAGE_MAX_COUNT = 3

  belongs_to :user
  belongs_to :game, optional: true
  has_many :comments, dependent: :destroy
  has_many :bookmarks, dependent: :delete_all
  has_many :post_taggings, dependent: :delete_all
  has_many :tags, through: :post_taggings
  has_many_attached :images

  validates :title, presence: true
  validates :body, presence: true
  validate :selected_game_exists
  validate :image_limits
  validate :tag_lengths, if: :tag_list_changed?
  after_save :update_tags, if: :tag_list_changed?

  def self.tagged_with(name)
    return all if name.blank?

    joins(:tags).where(tags: { normalized_name: Tag.normalize(name) })
  end

  def self.search(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"

    where(
      "title LIKE :pattern ESCAPE '!' OR body LIKE :pattern ESCAPE '!'",
      pattern: pattern
    )
  end

  def tag_list
    @tag_list_input || tags.map(&:name).join("、")
  end

  def tag_list=(value)
    @tag_list_input = value.to_s
  end

  private

  def selected_game_exists
    if game_id.present? && game.nil?
      errors.add(:base, "選択したゲームが見つかりません。選び直してください。")
    end
  end

  def tag_list_changed?
    !@tag_list_input.nil?
  end

  def entered_tag_names
    @tag_list_input.split(/[,、，]/).map(&:squish).reject(&:blank?).uniq { |name| Tag.normalize(name) }
  end

  def tag_lengths
    if entered_tag_names.any? { |name| [ name.length, Tag.normalize(name).length ].max > Tag::MAX_NAME_LENGTH }
      errors.add(:base, "タグは1つにつき#{Tag::MAX_NAME_LENGTH}文字以内にしてください。")
    end
  end

  def update_tags
    self.tags = entered_tag_names.map do |name|
      Tag.find_or_create_by!(normalized_name: Tag.normalize(name)) { |tag| tag.name = name }
    end.uniq
    @tag_list_input = nil
  end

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

# 投稿とゲーム・コメント・画像・タグ・保存の関連を定義し、保存前に入力内容を検証する。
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
  # 1投稿に複数の画像を添付するActive Storageの関連。
  has_many_attached :images

  validates :title, presence: true
  validates :body, presence: true
  validate :selected_game_exists
  validate :image_limits
  validate :tag_lengths, if: :tag_list_changed?
  # 投稿が保存できたときだけ、フォームで受け取ったタグ文字列を関連レコードへ反映する。
  after_save :update_tags, if: :tag_list_changed?

  # 入力タグを正規化して検索する。検索語が空なら現在の絞り込みをそのまま返す。
  def self.tagged_with(name)
    return all if name.blank?

    joins(:tags).where(tags: { normalized_name: Tag.normalize(name) })
  end

  # タイトルまたは本文の部分一致検索。既存の絞り込み条件にwhereを追加する。
  def self.search(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"

    where(
      "title LIKE :pattern ESCAPE '!' OR body LIKE :pattern ESCAPE '!'",
      pattern: pattern
    )
  end

  # 未保存の入力があればそれを優先し、通常は関連タグを読点区切りの文字列にする。
  def tag_list
    @tag_list_input || tags.map(&:name).join("、")
  end

  # フォームのタグ文字列を一時保持し、Postの保存後にタグの関連を更新する。
  def tag_list=(value)
    @tag_list_input = value.to_s
  end

  private

  # game_idが指定されているのに対応作品がなければ、モデルの検証エラーにする。
  def selected_game_exists
    if game_id.present? && game.nil?
      errors.add(:base, "選択したゲームが見つかりません。選び直してください。")
    end
  end

  # タグ欄の入力が渡されたかを判定し、タグ処理が必要なときだけ検証・更新する。
  def tag_list_changed?
    !@tag_list_input.nil?
  end

  # 区切り記号で分割し、空白・空要素・正規化後の重複を整理する。
  def entered_tag_names
    @tag_list_input.split(/[,、，]/).map(&:squish).reject(&:blank?).uniq { |name| Tag.normalize(name) }
  end

  # 入力名と正規化名の長い方を基準に、DBへ保存できるタグの長さを確認する。
  def tag_lengths
    if entered_tag_names.any? { |name| [ name.length, Tag.normalize(name).length ].max > Tag::MAX_NAME_LENGTH }
      errors.add(:base, "タグは1つにつき#{Tag::MAX_NAME_LENGTH}文字以内にしてください。")
    end
  end

  # 正規化名でタグを取得または作成し、投稿との関連を入力結果に置き換える。
  def update_tags
    self.tags = entered_tag_names.map do |name|
      Tag.find_or_create_by!(normalized_name: Tag.normalize(name)) { |tag| tag.name = name }
    end.uniq
    @tag_list_input = nil
  end

  # 今回保存する画像全体について最大3枚・形式・1枚5MBを検証する。ブラウザ側の制限と併用する。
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

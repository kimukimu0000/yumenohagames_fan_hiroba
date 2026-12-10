class Game < ApplicationRecord
  has_many :posts

  validates :title, :slug, :cover_image, presence: true
  validates :slug, uniqueness: true
end

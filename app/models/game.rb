class Game < ApplicationRecord
  validates :title, :slug, :cover_image, presence: true
  validates :slug, uniqueness: true
end

class Tag < ApplicationRecord
  MAX_NAME_LENGTH = 255

  def self.normalize(name)
    name.unicode_normalize.squish.downcase
  end
end

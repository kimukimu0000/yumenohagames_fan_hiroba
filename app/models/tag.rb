# タグ名の比較に使う正規化処理。表記の大文字・小文字や余分な空白を揃える。
class Tag < ApplicationRecord
  MAX_NAME_LENGTH = 255

  # Unicodeの表記、空白、大文字・小文字を揃え、タグを比較するためのキーにする。
  def self.normalize(name)
    name.unicode_normalize.squish.downcase
  end
end

class Group < ApplicationRecord
  belongs_to :creator, class_name: "User", optional: true

  validates :creator, presence: true, on: :create
  validates :name, :description, presence: true

    def self.search_by_name(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"
    where("name LIKE :pattern ESCAPE '!'", pattern: pattern)
  end
end

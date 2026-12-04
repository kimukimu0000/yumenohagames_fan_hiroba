class Group < ApplicationRecord
  belongs_to :creator, class_name: "User", optional: true
  has_many :group_members
  after_create :approve_creator_membership
  validates :creator, presence: true, on: :create
  validates :name, :description, presence: true

    def self.search_by_name(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"
    where("name LIKE :pattern ESCAPE '!'", pattern: pattern)
  end
    private

  def approve_creator_membership
    group_members.create!(user: creator, status: :approved)
  end
end

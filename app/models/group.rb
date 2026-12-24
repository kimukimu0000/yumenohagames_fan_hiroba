# グループの作成者・参加記録・検索を定義する。作成時に作成者自身を承認済みメンバーにする。
class Group < ApplicationRecord
  belongs_to :creator, class_name: "User", optional: true
  has_many :group_members
  after_create :approve_creator_membership
  validates :creator, presence: true, on: :create
  validates :name, :description, presence: true

    # 検索語をエスケープして、グループ名の部分一致検索を行う。
    def self.search_by_name(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword, "!")}%"
    where("name LIKE :pattern ESCAPE '!'", pattern: pattern)
  end
    private

  # グループ作成と同じトランザクション内で、作成者を承認済みメンバーとして登録する。
  def approve_creator_membership
    group_members.create!(user: creator, status: :approved)
  end
end

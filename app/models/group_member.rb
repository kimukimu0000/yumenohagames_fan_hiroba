# ユーザーとグループの中間モデル。statusで承認待ち・承認済み・拒否を表す。
class GroupMember < ApplicationRecord
  belongs_to :group
  belongs_to :user

  enum :status, { pending: 0, approved: 1, rejected: 2 }, validate: true
end

class BoardMember < ApplicationRecord
  belongs_to :board
  belongs_to :user

  enum :role, { member: 0, admin: 1 }

  validates :user_id, uniqueness: { scope: :board_id }
end

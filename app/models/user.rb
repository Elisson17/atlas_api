class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :confirmable, :validatable

  has_many :refresh_tokens, dependent: :destroy
  has_many :owned_boards, class_name: "Board", foreign_key: :owner_id, dependent: :destroy, inverse_of: :owner
  has_many :board_members, dependent: :destroy
  has_many :joined_boards, through: :board_members, source: :board
  has_many :board_favorites, dependent: :destroy
  has_many :favorite_boards, through: :board_favorites, source: :board
  has_many :created_cards, class_name: "Card", foreign_key: :creator_id, dependent: :nullify, inverse_of: :creator
  has_many :assigned_cards, class_name: "Card", foreign_key: :assignee_id, dependent: :nullify, inverse_of: :assignee
  has_many :comments, dependent: :destroy
  has_many :activities, dependent: :nullify
  has_many :notifications, dependent: :destroy

  has_one_attached :avatar

  enum :online_status, { offline: 0, online: 1, away: 2 }

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :username, presence: true, uniqueness: { case_sensitive: false },
            format: { with: /\A[a-zA-Z0-9_]+\z/ }, length: { minimum: 3, maximum: 30 }

  def full_name
    "#{first_name} #{last_name}"
  end

  def accessible_boards
    Board.left_joins(:board_members)
         .where("boards.owner_id = :id OR board_members.user_id = :id", id: id)
         .distinct
  end
end

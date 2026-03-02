class Board < ApplicationRecord
  belongs_to :owner, class_name: "User"
  has_many :board_members, dependent: :destroy
  has_many :members, through: :board_members, source: :user
  has_many :board_favorites, dependent: :destroy
  has_many :columns, -> { order(position: :asc) }, dependent: :destroy, inverse_of: :board
  has_many :labels, dependent: :destroy
  has_many :notifications, dependent: :destroy

  has_one_attached :cover

  enum :board_type, { personal: 0, team: 1 }

  validates :name, presence: true, length: { maximum: 100 }
  validates :invite_code, uniqueness: true, allow_nil: true

  before_create :generate_invite_code, if: :team?

  def member?(user)
    owner_id == user.id || board_members.exists?(user_id: user.id)
  end

  def admin?(user)
    owner_id == user.id || board_members.exists?(user_id: user.id, role: :admin)
  end

  def regenerate_invite_code!
    update!(invite_code: SecureRandom.alphanumeric(8).upcase)
  end

  private

  def generate_invite_code
    self.invite_code = SecureRandom.alphanumeric(8).upcase
  end
end

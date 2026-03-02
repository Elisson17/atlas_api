class BoardFavorite < ApplicationRecord
  belongs_to :user
  belongs_to :board

  validates :board_id, uniqueness: { scope: :user_id }
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  before_validation :set_position, on: :create

  private

  def set_position
    self.position ||= (user&.board_favorites&.maximum(:position) || -1) + 1
  end
end

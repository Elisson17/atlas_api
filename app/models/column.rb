class Column < ApplicationRecord
  belongs_to :board
  has_many :cards, -> { order(position: :asc) }, dependent: :destroy, inverse_of: :column

  validates :name, presence: true, length: { maximum: 50 }
  validates :color, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  before_validation :set_position, on: :create

  private

  def set_position
    self.position ||= (board&.columns&.maximum(:position) || -1) + 1
  end
end

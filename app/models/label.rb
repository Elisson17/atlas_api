class Label < ApplicationRecord
  belongs_to :board
  has_many :card_labels, dependent: :destroy
  has_many :cards, through: :card_labels

  validates :name, presence: true, length: { maximum: 50 }
  validates :color, presence: true
end

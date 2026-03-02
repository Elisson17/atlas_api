class Card < ApplicationRecord
  belongs_to :column
  belongs_to :creator, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true

  has_many :card_labels, dependent: :destroy
  has_many :labels, through: :card_labels
  has_many :comments, -> { order(created_at: :desc) }, dependent: :destroy, inverse_of: :card
  has_many :activities, -> { order(created_at: :desc) }, dependent: :destroy, inverse_of: :card
  has_many_attached :attachments

  enum :priority, { urgent: 1, high: 2, medium: 3, low: 4 }

  validates :title, presence: true, length: { maximum: 255 }
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :due_date_after_start_date

  before_validation :set_position, on: :create

  def board
    column&.board
  end

  private

  def set_position
    self.position ||= (column&.cards&.maximum(:position) || -1) + 1
  end

  def due_date_after_start_date
    return unless start_date.present? && due_date.present?

    errors.add(:due_date, "must be after start date") if due_date < start_date
  end
end

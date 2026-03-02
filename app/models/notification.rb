class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :card, optional: true
  belongs_to :board, optional: true

  enum :notification_type, {
    assigned_to_card: 0,
    mentioned_in_comment: 1,
    card_updated: 2,
    member_joined: 3,
    member_removed: 4,
    board_invitation: 5
  }

  validates :notification_type, presence: true
  validates :message, presence: true

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  def read?
    read_at.present?
  end

  def mark_as_read!
    update!(read_at: Time.current)
  end
end

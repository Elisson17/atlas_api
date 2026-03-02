class Activity < ApplicationRecord
  belongs_to :card
  belongs_to :user

  enum :action, {
    card_created: 0,
    card_moved: 1,
    title_changed: 2,
    description_changed: 3,
    priority_changed: 4,
    assignee_changed: 5,
    label_added: 6,
    label_removed: 7,
    comment_added: 8,
    due_date_changed: 9,
    start_date_changed: 10,
    attachment_added: 11,
    attachment_removed: 12
  }

  validates :action, presence: true
end

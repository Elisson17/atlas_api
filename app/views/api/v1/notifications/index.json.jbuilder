json.notifications @notifications do |notification|
  json.extract! notification, :id, :notification_type, :message, :read_at, :created_at
  json.card_id notification.card_id
  json.board_id notification.board_id
end

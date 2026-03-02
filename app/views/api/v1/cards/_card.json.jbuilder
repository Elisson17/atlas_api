json.extract! card, :id, :title, :description, :priority, :position, :start_date, :due_date, :created_at, :updated_at

json.column do
  json.extract! card.column, :id, :name
end

json.creator do
  json.extract! card.creator, :id, :username, :first_name, :last_name
end

json.assignee do
  if card.assignee
    json.extract! card.assignee, :id, :username, :first_name, :last_name
  else
    json.nil!
  end
end

json.labels card.labels do |label|
  json.extract! label, :id, :name, :color
end

json.comments_count card.comments.size
json.attachments_count card.attachments.size

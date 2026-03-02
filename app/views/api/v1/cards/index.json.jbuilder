json.cards @cards do |card|
  json.extract! card, :id, :title, :priority, :position, :start_date, :due_date
  json.labels card.labels do |label|
    json.extract! label, :id, :name, :color
  end
  json.creator do
    json.extract! card.creator, :id, :username
  end
  json.assignee do
    if card.assignee
      json.extract! card.assignee, :id, :username
    else
      json.nil!
    end
  end
end

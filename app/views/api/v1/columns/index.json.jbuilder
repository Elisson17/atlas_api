json.columns @columns do |column|
  json.partial! "api/v1/columns/column", column: column
  json.cards column.cards do |card|
    json.extract! card, :id, :title, :priority, :position, :start_date, :due_date, :column_id
    json.labels card.labels do |label|
      json.extract! label, :id, :name, :color
    end
    json.creator do
      json.extract! card.creator, :id, :username
    end
    json.assignee do
      if card.assignee
        json.extract! card.assignee, :id, :username, :first_name, :last_name
      else
        json.nil!
      end
    end
  end
end

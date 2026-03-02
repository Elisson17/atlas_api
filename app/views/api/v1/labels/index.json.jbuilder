json.labels @labels do |label|
  json.extract! label, :id, :name, :color, :board_id
end

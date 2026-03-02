json.activities @activities do |activity|
  json.extract! activity, :id, :action, :metadata, :created_at
  json.user do
    json.extract! activity.user, :id, :username
  end
end

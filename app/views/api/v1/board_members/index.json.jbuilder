json.owner do
  json.extract! @owner, :id, :username, :first_name, :last_name, :online_status
  json.avatar_url @owner.avatar.attached? ? FileService.url(@owner.avatar) : nil
end

json.members @members do |member|
  json.id member.id
  json.role member.role
  json.joined_at member.created_at
  json.user do
    json.extract! member.user, :id, :username, :first_name, :last_name, :online_status
    json.avatar_url member.user.avatar.attached? ? FileService.url(member.user.avatar) : nil
  end
end

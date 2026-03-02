json.extract! board, :id, :name, :description, :board_type, :invite_code, :created_at, :updated_at
json.owner do
  json.extract! board.owner, :id, :username, :first_name, :last_name
end
json.cover_url board.cover.attached? ? FileService.url(board.cover) : nil
json.members_count board.board_members.size + 1

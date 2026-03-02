json.boards @boards do |board|
  json.partial! "api/v1/boards/board", board: board
  json.is_favorite @favorites.include?(board.id)
end

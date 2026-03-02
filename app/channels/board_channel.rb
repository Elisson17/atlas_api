class BoardChannel < ApplicationCable::Channel
  def subscribed
    board = Board.find(params[:board_id])
    reject unless board.member?(current_user)

    stream_for board
  end
end

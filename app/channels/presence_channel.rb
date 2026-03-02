class PresenceChannel < ApplicationCable::Channel
  def subscribed
    board = Board.find(params[:board_id])
    reject unless board.member?(current_user)

    stream_from "presence_board_#{board.id}"
    appear
  end

  def appear
    current_user.update_columns(online_status: :online, last_seen_at: Time.current)
    broadcast_presence("user_online")
  end

  def away
    current_user.update_columns(online_status: :away, last_seen_at: Time.current)
    broadcast_presence("user_away")
  end

  def unsubscribed
    current_user.update_columns(online_status: :offline, last_seen_at: Time.current)
    broadcast_presence("user_offline")
  end

  private

  def broadcast_presence(status)
    ActionCable.server.broadcast(
      "presence_board_#{params[:board_id]}",
      {
        type: status,
        user: {
          id: current_user.id,
          username: current_user.username,
          online_status: current_user.online_status,
          last_seen_at: current_user.last_seen_at
        }
      }
    )
  end
end

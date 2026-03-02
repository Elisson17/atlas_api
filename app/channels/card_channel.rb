class CardChannel < ApplicationCable::Channel
  def subscribed
    card = Card.find(params[:card_id])
    reject unless card.board&.member?(current_user)

    stream_for card
  end
end

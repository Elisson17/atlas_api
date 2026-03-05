class Api::V1::ActivitiesController < Api::V1::BaseController
  def index
    card = Card.find(params[:card_id])
    authorize_board_access!(card.board)

    @activities = card.activities.includes(:user).order(created_at: :desc)
  end
end

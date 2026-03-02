module Api
  module V1
    class ActivitiesController < BaseController
      def index
        card = Card.find(params[:card_id])
        authorize_board_access!(card.board)

        @activities = card.activities.includes(:user).order(created_at: :desc)
      end
    end
  end
end

module Api
  module V1
    class BoardFavoritesController < BaseController
      before_action :set_board

      def create
        favorite = current_user.board_favorites.find_or_initialize_by(board: @board)

        if favorite.new_record?
          favorite.save!
          render json: { message: "Board favorited", position: favorite.position }, status: :created
        else
          render json: { message: "Already favorited" }, status: :ok
        end
      end

      def destroy
        favorite = current_user.board_favorites.find_by!(board: @board)
        favorite.destroy!
        render json: { message: "Board unfavorited" }, status: :ok
      end

      private

      def set_board
        @board = Board.find(params[:board_id])
      end
    end
  end
end

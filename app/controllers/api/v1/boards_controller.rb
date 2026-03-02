module Api
  module V1
    class BoardsController < BaseController
      before_action :set_board, only: %i[show update destroy regenerate_invite_code]
      before_action -> { authorize_board_access!(@board) }, only: %i[show]
      before_action -> { authorize_board_admin!(@board) }, only: %i[update destroy regenerate_invite_code]

      def index
        @boards = current_user.accessible_boards
        @favorites = current_user.board_favorites.pluck(:board_id)
      end

      def show; end

      def create
        @board = current_user.owned_boards.build(board_params)

        if @board.save
          render :show, status: :created
        else
          render json: { errors: @board.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @board.update(board_params)
          BoardChannel.broadcast_to(@board, { type: "board_updated", board: { id: @board.id, name: @board.name } })
          render :show
        else
          render json: { errors: @board.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @board.destroy!
        render json: { message: "Board deleted" }, status: :ok
      end

      def join
        board = Board.team.find_by!(invite_code: params[:invite_code])

        if board.member?(current_user)
          return render json: { error: "Already a member" }, status: :unprocessable_entity
        end

        board.board_members.create!(user: current_user, role: :member)
        BoardChannel.broadcast_to(board, { type: "member_joined", user: { id: current_user.id, username: current_user.username } })
        @board = board
        render :show, status: :created
      end

      def regenerate_invite_code
        @board.regenerate_invite_code!
        render :show
      end

      private

      def set_board
        @board = Board.find(params[:id])
      end

      def board_params
        params.require(:board).permit(:name, :description, :board_type)
      end
    end
  end
end

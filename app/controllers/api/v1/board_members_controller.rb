module Api
  module V1
    class BoardMembersController < BaseController
      before_action :set_board
      before_action -> { authorize_board_access!(@board) }, only: %i[index]
      before_action -> { authorize_board_admin!(@board) }, only: %i[update destroy]

      def index
        @members = @board.board_members.includes(:user)
        @owner = @board.owner
      end

      def update
        member = @board.board_members.find(params[:id])

        if member.update(role: params[:role])
          render json: { id: member.id, user_id: member.user_id, role: member.role }, status: :ok
        else
          render json: { errors: member.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        member = @board.board_members.find(params[:id])
        member.destroy!
        BoardChannel.broadcast_to(@board, { type: "member_left", user_id: member.user_id })
        render json: { message: "Member removed" }, status: :ok
      end

      private

      def set_board
        @board = Board.find(params[:board_id])
      end
    end
  end
end

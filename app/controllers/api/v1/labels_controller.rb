module Api
  module V1
    class LabelsController < BaseController
      before_action :set_board, only: %i[index create]
      before_action :set_label, only: %i[update destroy]
      before_action -> { authorize_board_access!(@board) }

      def index
        @labels = @board.labels
      end

      def create
        @label = @board.labels.build(label_params)

        if @label.save
          BoardChannel.broadcast_to(@board, { type: "label_created", label: { id: @label.id, name: @label.name, color: @label.color } })
          render :show, status: :created
        else
          render json: { errors: @label.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @label.update(label_params)
          BoardChannel.broadcast_to(@board, { type: "label_updated", label: { id: @label.id, name: @label.name, color: @label.color } })
          render :show
        else
          render json: { errors: @label.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @label.destroy!
        BoardChannel.broadcast_to(@board, { type: "label_deleted", label_id: @label.id })
        render json: { message: "Label deleted" }, status: :ok
      end

      private

      def set_board
        @board = Board.find(params[:board_id])
      end

      def set_label
        @label = Label.find(params[:id])
        @board = @label.board
      end

      def label_params
        params.require(:label).permit(:name, :color)
      end
    end
  end
end

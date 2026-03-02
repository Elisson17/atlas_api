module Api
  module V1
    class ColumnsController < BaseController
      before_action :set_board, only: %i[index create]
      before_action :set_column, only: %i[update destroy]
      before_action -> { authorize_board_access!(@board) }

      def index
        @columns = @board.columns.includes(cards: [ :labels, :creator, :assignee ])
      end

      def create
        @column = @board.columns.build(column_params)

        if @column.save
          BoardChannel.broadcast_to(@board, { type: "column_created", column: { id: @column.id, name: @column.name, position: @column.position } })
          render :show, status: :created
        else
          render json: { errors: @column.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @column.update(column_params)
          BoardChannel.broadcast_to(@board, { type: "column_updated", column: { id: @column.id, name: @column.name, color: @column.color } })
          render :show
        else
          render json: { errors: @column.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @column.destroy!
        BoardChannel.broadcast_to(@board, { type: "column_deleted", column_id: @column.id })
        render json: { message: "Column deleted" }, status: :ok
      end

      def reorder
        params[:columns].each do |col|
          Column.where(id: col[:id]).update_all(position: col[:position])
        end

        board = Column.find(params[:columns].first[:id]).board
        BoardChannel.broadcast_to(board, { type: "columns_reordered" })
        render json: { message: "Columns reordered" }, status: :ok
      end

      private

      def set_board
        @board = Board.find(params[:board_id])
      end

      def set_column
        @column = Column.find(params[:id])
        @board = @column.board
      end

      def column_params
        params.require(:column).permit(:name, :color, :position)
      end
    end
  end
end

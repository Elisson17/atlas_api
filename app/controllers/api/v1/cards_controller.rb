module Api
  module V1
    class CardsController < BaseController
      before_action :set_column, only: %i[index create]
      before_action :set_card, only: %i[show update destroy move]
      before_action -> { authorize_board_access!(@board) }

      def index
        @cards = @column.cards.includes(:labels, :creator, :assignee)
      end

      def show; end

      def create
        @card = @column.cards.build(card_params)
        @card.creator = current_user

        if @card.save
          ActivityTracker.track(card: @card, user: current_user, action: :card_created)
          BoardChannel.broadcast_to(@board, { type: "card_created", column_id: @column.id, card: { id: @card.id, title: @card.title, position: @card.position } })
          render :show, status: :created
        else
          render json: { errors: @card.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        tracked_fields = @card.attributes.slice("title", "description", "priority", "assignee_id", "due_date", "start_date")

        if @card.update(card_params)
          changes = tracked_fields.each_with_object({}) do |(field, old_val), hash|
            new_val = @card.send(field)
            hash[field] = [ old_val, new_val ] if old_val != new_val
          end

          ActivityTracker.track_changes(card: @card, user: current_user, changes: changes) if changes.any?
          BoardChannel.broadcast_to(@board, { type: "card_updated", card: { id: @card.id, title: @card.title, column_id: @card.column_id } })
          render :show
        else
          render json: { errors: @card.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @card.destroy!
        BoardChannel.broadcast_to(@board, { type: "card_deleted", card_id: @card.id, column_id: @card.column_id })
        render json: { message: "Card deleted" }, status: :ok
      end

      def move
        from_column = @card.column
        target_column = params[:column_id] ? Column.find(params[:column_id]) : from_column
        target_position = params[:position].to_i

        ActiveRecord::Base.transaction do
          if target_column.id != from_column.id
            from_column.cards.where("position > ?", @card.position).update_all("position = position - 1")
            target_column.cards.where("position >= ?", target_position).update_all("position = position + 1")
            @card.update!(column: target_column, position: target_position)
          else
            if target_position < @card.position
              from_column.cards.where("position >= ? AND position < ? AND id != ?", target_position, @card.position, @card.id)
                         .update_all("position = position + 1")
            elsif target_position > @card.position
              from_column.cards.where("position > ? AND position <= ? AND id != ?", @card.position, target_position, @card.id)
                         .update_all("position = position - 1")
            end
            @card.update!(position: target_position)
          end
        end

        if target_column.id != from_column.id
          ActivityTracker.track(
            card: @card, user: current_user, action: :card_moved,
            metadata: { from_column: from_column.name, to_column: target_column.name, from_column_id: from_column.id, to_column_id: target_column.id }
          )
        end

        BoardChannel.broadcast_to(@board, { type: "card_moved", card: { id: @card.id, column_id: target_column.id, position: target_position } })
        render :show
      end

      private

      def set_column
        @column = Column.find(params[:column_id])
        @board = @column.board
      end

      def set_card
        @card = Card.includes(:labels, :creator, :assignee, :column).find(params[:id])
        @board = @card.board
      end

      def card_params
        params.require(:card).permit(:title, :description, :priority, :assignee_id, :start_date, :due_date, :position)
      end
    end
  end
end

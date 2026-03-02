module Api
  module V1
    class CardLabelsController < BaseController
      before_action :set_card, only: %i[create]

      def create
        label = Label.find(params[:label_id])
        card_label = @card.card_labels.find_or_create_by!(label: label)

        ActivityTracker.track(card: @card, user: current_user, action: :label_added, metadata: { label_name: label.name, label_id: label.id })
        BoardChannel.broadcast_to(@card.board, { type: "card_updated", card: { id: @card.id, column_id: @card.column_id } })

        render json: { id: card_label.id, card_id: @card.id, label_id: label.id }, status: :created
      end

      def destroy
        card_label = CardLabel.find(params[:id])
        card = card_label.card
        label = card_label.label
        board = card.board

        authorize_board_access!(board)

        card_label.destroy!
        ActivityTracker.track(card: card, user: current_user, action: :label_removed, metadata: { label_name: label.name, label_id: label.id })
        BoardChannel.broadcast_to(board, { type: "card_updated", card: { id: card.id, column_id: card.column_id } })

        render json: { message: "Label removed from card" }, status: :ok
      end

      private

      def set_card
        @card = Card.find(params[:card_id])
        authorize_board_access!(@card.board)
      end
    end
  end
end

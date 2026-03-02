module Api
  module V1
    class CommentsController < BaseController
      before_action :set_card, only: %i[index create]
      before_action :set_comment, only: %i[update destroy]

      def index
        @comments = @card.comments.includes(:user)
      end

      def create
        @comment = @card.comments.build(comment_params)
        @comment.user = current_user

        if @comment.save
          ActivityTracker.track(card: @card, user: current_user, action: :comment_added, metadata: { comment_id: @comment.id })
          CardChannel.broadcast_to(@card, { type: "comment_added", comment: { id: @comment.id, body: @comment.body, user: { id: current_user.id, username: current_user.username } } })
          render :show, status: :created
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        authorize_comment_owner!
        return if performed?

        if @comment.update(comment_params)
          CardChannel.broadcast_to(@comment.card, { type: "comment_updated", comment: { id: @comment.id, body: @comment.body } })
          render :show
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize_comment_owner!
        return if performed?

        card = @comment.card
        @comment.destroy!
        CardChannel.broadcast_to(card, { type: "comment_deleted", comment_id: @comment.id })
        render json: { message: "Comment deleted" }, status: :ok
      end

      private

      def set_card
        @card = Card.find(params[:card_id])
        authorize_board_access!(@card.board)
      end

      def set_comment
        @comment = Comment.find(params[:id])
        authorize_board_access!(@comment.card.board)
      end

      def authorize_comment_owner!
        return if @comment.user_id == current_user.id || @comment.card.board.admin?(current_user)

        render json: { error: "Not authorized" }, status: :forbidden
      end

      def comment_params
        params.require(:comment).permit(:body)
      end
    end
  end
end

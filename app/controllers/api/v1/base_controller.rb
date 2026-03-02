module Api
  module V1
    class BaseController < ApplicationController
      include Authenticatable

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity_error
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      def not_found
        render json: { error: "Record not found" }, status: :not_found
      end

      def unprocessable_entity_error(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
      end

      def bad_request(exception)
        render json: { error: exception.message }, status: :bad_request
      end

      def authorize_board_access!(board)
        return if board.member?(current_user)

        render json: { error: "Access denied" }, status: :forbidden
      end

      def authorize_board_admin!(board)
        return if board.admin?(current_user)

        render json: { error: "Admin access required" }, status: :forbidden
      end
    end
  end
end

module Api
  module V1
    module Auth
      class ConfirmationsController < ApplicationController
        def show
          user = User.confirm_by_token(params[:token])

          if user.errors.empty?
            redirect_to "#{ENV.fetch('FRONTEND_URL')}/auth/confirmed", allow_other_host: true
          else
            redirect_to "#{ENV.fetch('FRONTEND_URL')}/auth/confirmation-error", allow_other_host: true
          end
        end

        def resend
          user = User.find_by(email: params[:email]&.downcase&.strip)

          if user && !user.confirmed?
            user.send_confirmation_instructions
          end

          render json: { message: "If the email exists and is unconfirmed, instructions have been sent" }, status: :ok
        end
      end
    end
  end
end

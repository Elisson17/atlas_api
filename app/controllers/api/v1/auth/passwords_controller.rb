module Api
  module V1
    module Auth
      class PasswordsController < ApplicationController
        def forgot
          user = User.find_by(email: params[:email]&.downcase&.strip)
          user&.send_reset_password_instructions

          render json: { message: "If the email exists, reset instructions have been sent" }, status: :ok
        end

        def reset
          user = User.reset_password_by_token(
            reset_password_token: params[:token],
            password: params[:password],
            password_confirmation: params[:password_confirmation]
          )

          if user.errors.empty?
            TokenService.revoke_all(user)
            render json: { message: "Password reset successfully" }, status: :ok
          else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end

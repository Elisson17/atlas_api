module Api
  module V1
    module Auth
      class RegistrationsController < ApplicationController
        def create
          user = User.new(registration_params)

          if user.save
            render json: { message: "Confirmation email sent to #{user.email}" }, status: :created
          else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
          end
        end

        private

        def registration_params
          params.require(:user).permit(:email, :password, :password_confirmation, :first_name, :last_name, :username)
        end
      end
    end
  end
end

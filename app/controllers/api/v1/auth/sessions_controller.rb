module Api
  module V1
    module Auth
      class SessionsController < ApplicationController
        def create
          user = User.find_by(email: params[:email]&.downcase&.strip)

          if user&.valid_password?(params[:password])
            unless user.confirmed?
              return render json: { error: "Please confirm your email first" }, status: :unauthorized
            end

            access_token = TokenService.encode(user.id)
            refresh_token = TokenService.create_refresh_token(user, request)

            render json: {
              access_token: access_token,
              refresh_token: refresh_token,
              user: user_payload(user)
            }, status: :ok
          else
            render json: { error: "Invalid email or password" }, status: :unauthorized
          end
        end

        def destroy
          token = extract_refresh_token
          TokenService.revoke(token) if token
          render json: { message: "Logged out successfully" }, status: :ok
        end

        def destroy_all
          authenticate!
          return if performed?

          TokenService.revoke_all(@current_user)
          render json: { message: "All sessions revoked" }, status: :ok
        end

        private

        def extract_refresh_token
          params[:refresh_token]
        end

        def authenticate!
          token = request.headers["Authorization"]&.split(" ")&.last
          raise AuthenticationError, "Missing token" unless token

          payload = TokenService.decode(token)
          @current_user = User.find(payload[:user_id])
        rescue AuthenticationError, ActiveRecord::RecordNotFound
          render json: { error: "Unauthorized" }, status: :unauthorized
        end

        def user_payload(user)
          {
            id: user.id,
            email: user.email,
            first_name: user.first_name,
            last_name: user.last_name,
            username: user.username,
            google_connected: user.google_connected
          }
        end
      end
    end
  end
end

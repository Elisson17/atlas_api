module Api
  module V1
    module Auth
      class GoogleController < ApplicationController
        def create
          google_data = GoogleAuthService.verify(params[:id_token])
          user = GoogleAuthService.find_or_create_user(google_data)

          access_token = TokenService.encode(user.id)
          refresh_token = TokenService.create_refresh_token(user, request)

          render json: {
            access_token: access_token,
            refresh_token: refresh_token,
            user: {
              id: user.id,
              email: user.email,
              first_name: user.first_name,
              last_name: user.last_name,
              username: user.username,
              google_connected: user.google_connected
            }
          }, status: :ok
        rescue GoogleAuthService::InvalidTokenError => e
          render json: { error: e.message }, status: :unauthorized
        end
      end
    end
  end
end

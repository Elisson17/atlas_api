module Api
  module V1
    class ProfilesController < BaseController
      def show
        @user = current_user
      end

      def update
        @user = current_user
        if @user.update(profile_params)
          render :show
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def avatar
        FileService.upload(current_user, :avatar, params[:avatar], config_key: :avatar)
        @user = current_user
        render :show
      rescue FileService::ValidationError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def password
        unless current_user.valid_password?(params[:current_password])
          return render json: { error: "Current password is incorrect" }, status: :unprocessable_entity
        end

        if current_user.update(password: params[:password], password_confirmation: params[:password_confirmation])
          TokenService.revoke_all(current_user)
          access_token = TokenService.encode(current_user.id)
          refresh_token = TokenService.create_refresh_token(current_user, request)
          render json: { message: "Password updated", access_token: access_token, refresh_token: refresh_token }, status: :ok
        else
          render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def google_connect
        GoogleAuthService.connect(current_user, params[:id_token])
        @user = current_user.reload
        render :show
      rescue GoogleAuthService::InvalidTokenError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def google_disconnect
        GoogleAuthService.disconnect(current_user)
        @user = current_user.reload
        render :show
      rescue GoogleAuthService::InvalidTokenError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      private

      def profile_params
        params.require(:user).permit(:first_name, :last_name, :username, :bio)
      end
    end
  end
end

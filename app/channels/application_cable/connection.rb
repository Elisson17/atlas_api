module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      token = request.params[:token]
      reject_unauthorized_connection unless token

      payload = TokenService.decode(token)
      User.find(payload[:user_id])
    rescue AuthenticationError, ActiveRecord::RecordNotFound
      reject_unauthorized_connection
    end
  end
end

module Api
  module V1
    class NotificationsController < BaseController
      def index
        @notifications = current_user.notifications.recent.limit(50)
      end

      def read
        notification = current_user.notifications.find(params[:id])
        notification.mark_as_read!
        render json: { id: notification.id, read_at: notification.read_at }, status: :ok
      end

      def read_all
        current_user.notifications.unread.update_all(read_at: Time.current)
        render json: { message: "All notifications marked as read" }, status: :ok
      end
    end
  end
end

class CleanupOldNotificationsJob < ApplicationJob
  queue_as :default

  def perform
    Notification.where.not(read_at: nil).where("read_at < ?", 90.days.ago).delete_all
  end
end

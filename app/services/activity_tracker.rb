class ActivityTracker
  class << self
    def track(card:, user:, action:, metadata: {})
      activity = card.activities.create!(
        user: user,
        action: action,
        metadata: metadata
      )

      broadcast_activity(card, activity)
      activity
    end

    def track_changes(card:, user:, changes:)
      changes.each do |field, (old_value, new_value)|
        action = action_for_field(field)
        next unless action

        track(
          card: card,
          user: user,
          action: action,
          metadata: { from: old_value, to: new_value }
        )
      end
    end

    private

    def action_for_field(field)
      {
        "title" => :title_changed,
        "description" => :description_changed,
        "priority" => :priority_changed,
        "assignee_id" => :assignee_changed,
        "due_date" => :due_date_changed,
        "start_date" => :start_date_changed
      }[field.to_s]
    end

    def broadcast_activity(card, activity)
      CardChannel.broadcast_to(card, {
        type: "activity_created",
        activity: {
          id: activity.id,
          action: activity.action,
          metadata: activity.metadata,
          user: { id: activity.user.id, username: activity.user.username },
          created_at: activity.created_at
        }
      })
    rescue => e
      Rails.logger.error("ActivityTracker broadcast error: #{e.message}")
    end
  end
end

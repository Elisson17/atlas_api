require "rails_helper"

RSpec.describe ActivityTracker do
  let(:user) { create(:user) }
  let(:card) { create(:card) }

  before do
    # Stub broadcast to avoid ActionCable dependency in unit tests
    allow(CardChannel).to receive(:broadcast_to)
  end

  describe ".track" do
    it "creates an Activity record" do
      expect {
        described_class.track(card: card, user: user, action: :card_created)
      }.to change(Activity, :count).by(1)
    end

    it "creates an activity with correct attributes" do
      activity = described_class.track(
        card: card,
        user: user,
        action: :card_created,
        metadata: { source: "api" }
      )

      expect(activity).to be_persisted
      expect(activity.card).to eq(card)
      expect(activity.user).to eq(user)
      expect(activity.action).to eq("card_created")
      expect(activity.metadata).to eq("source" => "api")
    end

    it "broadcasts the activity to CardChannel" do
      described_class.track(card: card, user: user, action: :card_created)

      expect(CardChannel).to have_received(:broadcast_to).with(
        card,
        hash_including(type: "activity_created")
      )
    end
  end

  describe ".track_changes" do
    it "creates activities for tracked field changes" do
      changes = {
        "title" => [ "Old Title", "New Title" ],
        "priority" => [ "low", "high" ]
      }

      expect {
        described_class.track_changes(card: card, user: user, changes: changes)
      }.to change(Activity, :count).by(2)
    end

    it "sets correct action and metadata for each change" do
      changes = {
        "title" => [ "Old Title", "New Title" ]
      }

      described_class.track_changes(card: card, user: user, changes: changes)

      activity = Activity.last
      expect(activity.action).to eq("title_changed")
      expect(activity.metadata).to eq("from" => "Old Title", "to" => "New Title")
    end

    it "ignores untracked fields" do
      changes = {
        "title" => [ "Old", "New" ],
        "position" => [ 0, 1 ],
        "updated_at" => [ 1.hour.ago, Time.current ]
      }

      expect {
        described_class.track_changes(card: card, user: user, changes: changes)
      }.to change(Activity, :count).by(1)
    end

    it "creates activities for all supported tracked fields" do
      changes = {
        "title" => [ "Old", "New" ],
        "description" => [ nil, "A description" ],
        "priority" => [ "low", "high" ],
        "assignee_id" => [ nil, 1 ],
        "due_date" => [ nil, "2026-04-01" ],
        "start_date" => [ nil, "2026-03-01" ]
      }

      expect {
        described_class.track_changes(card: card, user: user, changes: changes)
      }.to change(Activity, :count).by(6)
    end

    it "does nothing when changes hash is empty" do
      expect {
        described_class.track_changes(card: card, user: user, changes: {})
      }.not_to change(Activity, :count)
    end
  end
end

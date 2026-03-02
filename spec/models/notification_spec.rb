require "rails_helper"

RSpec.describe Notification, type: :model do
  subject { build(:notification) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:card).optional }
    it { is_expected.to belong_to(:board).optional }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:notification_type).with_values(
        assigned_to_card: 0,
        mentioned_in_comment: 1,
        card_updated: 2,
        member_joined: 3,
        member_removed: 4,
        board_invitation: 5
      )
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:notification_type) }
    it { is_expected.to validate_presence_of(:message) }
  end

  describe "scopes" do
    describe ".unread" do
      it "returns only notifications where read_at is nil" do
        unread_notification = create(:notification)
        create(:notification, :read)

        expect(Notification.unread).to contain_exactly(unread_notification)
      end
    end

    describe ".recent" do
      it "returns notifications ordered by created_at desc" do
        old_notification = create(:notification, created_at: 2.days.ago)
        new_notification = create(:notification, created_at: 1.hour.ago)

        expect(Notification.recent).to eq([ new_notification, old_notification ])
      end
    end
  end

  describe "#read?" do
    it "returns true when read_at is present" do
      notification = build(:notification, :read)
      expect(notification.read?).to be true
    end

    it "returns false when read_at is nil" do
      notification = build(:notification)
      expect(notification.read?).to be false
    end
  end

  describe "#mark_as_read!" do
    it "sets read_at to the current time" do
      notification = create(:notification)
      notification.mark_as_read!
      expect(notification.reload.read_at).to be_within(2.seconds).of(Time.current)
    end

    it "makes the notification read" do
      notification = create(:notification)
      notification.mark_as_read!
      expect(notification.read?).to be true
    end
  end
end

require "rails_helper"

RSpec.describe Activity, type: :model do
  subject { build(:activity) }

  describe "associations" do
    it { is_expected.to belong_to(:card) }
    it { is_expected.to belong_to(:user) }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:action).with_values(
        card_created: 0,
        card_moved: 1,
        title_changed: 2,
        description_changed: 3,
        priority_changed: 4,
        assignee_changed: 5,
        label_added: 6,
        label_removed: 7,
        comment_added: 8,
        due_date_changed: 9,
        start_date_changed: 10,
        attachment_added: 11,
        attachment_removed: 12
      )
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:action) }
  end
end

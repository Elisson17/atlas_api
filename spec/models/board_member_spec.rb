require "rails_helper"

RSpec.describe BoardMember, type: :model do
  subject { build(:board_member) }

  describe "associations" do
    it { is_expected.to belong_to(:board) }
    it { is_expected.to belong_to(:user) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:role).with_values(member: 0, admin: 1) }
  end

  describe "validations" do
    it { is_expected.to validate_uniqueness_of(:user_id).scoped_to(:board_id) }
  end
end

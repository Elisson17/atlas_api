require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe "devise modules" do
    it "includes database_authenticatable" do
      expect(User.devise_modules).to include(:database_authenticatable)
    end

    it "includes registerable" do
      expect(User.devise_modules).to include(:registerable)
    end

    it "includes recoverable" do
      expect(User.devise_modules).to include(:recoverable)
    end

    it "includes confirmable" do
      expect(User.devise_modules).to include(:confirmable)
    end

    it "includes validatable" do
      expect(User.devise_modules).to include(:validatable)
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:refresh_tokens).dependent(:destroy) }
    it { is_expected.to have_many(:owned_boards).class_name("Board").with_foreign_key(:owner_id).dependent(:destroy).inverse_of(:owner) }
    it { is_expected.to have_many(:board_members).dependent(:destroy) }
    it { is_expected.to have_many(:joined_boards).through(:board_members).source(:board) }
    it { is_expected.to have_many(:board_favorites).dependent(:destroy) }
    it { is_expected.to have_many(:favorite_boards).through(:board_favorites).source(:board) }
    it { is_expected.to have_many(:created_cards).class_name("Card").with_foreign_key(:creator_id).dependent(:nullify).inverse_of(:creator) }
    it { is_expected.to have_many(:assigned_cards).class_name("Card").with_foreign_key(:assignee_id).dependent(:nullify).inverse_of(:assignee) }
    it { is_expected.to have_many(:comments).dependent(:destroy) }
    it { is_expected.to have_many(:activities).dependent(:nullify) }
    it { is_expected.to have_many(:notifications).dependent(:destroy) }

    it "has one attached avatar" do
      expect(User.new.avatar).to be_an_instance_of(ActiveStorage::Attached::One)
    end
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:online_status).with_values(offline: 0, online: 1, away: 2) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:first_name) }
    it { is_expected.to validate_presence_of(:last_name) }
    it { is_expected.to validate_presence_of(:username) }
    it { is_expected.to validate_uniqueness_of(:username).case_insensitive }
    it { is_expected.to validate_length_of(:username).is_at_least(3).is_at_most(30) }

    it { is_expected.to allow_value("valid_user").for(:username) }
    it { is_expected.to allow_value("User123").for(:username) }
    it { is_expected.to allow_value("test_user_1").for(:username) }
    it { is_expected.not_to allow_value("invalid user").for(:username) }
    it { is_expected.not_to allow_value("user@name").for(:username) }
    it { is_expected.not_to allow_value("user.name").for(:username) }
    it { is_expected.not_to allow_value("user-name").for(:username) }
  end

  describe "#full_name" do
    it "returns the first name and last name concatenated" do
      user = build(:user, first_name: "John", last_name: "Doe")
      expect(user.full_name).to eq("John Doe")
    end

    it "handles different name combinations" do
      user = build(:user, first_name: "Jane", last_name: "Smith")
      expect(user.full_name).to eq("Jane Smith")
    end
  end
end

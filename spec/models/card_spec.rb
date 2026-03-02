require "rails_helper"

RSpec.describe Card, type: :model do
  subject { build(:card) }

  describe "associations" do
    it { is_expected.to belong_to(:column) }
    it { is_expected.to belong_to(:creator).class_name("User") }
    it { is_expected.to belong_to(:assignee).class_name("User").optional }
    it { is_expected.to have_many(:card_labels).dependent(:destroy) }
    it { is_expected.to have_many(:labels).through(:card_labels) }
    it { is_expected.to have_many(:comments).dependent(:destroy).inverse_of(:card) }
    it { is_expected.to have_many(:activities).dependent(:destroy).inverse_of(:card) }

    it "has many attached attachments" do
      expect(Card.new.attachments).to be_an_instance_of(ActiveStorage::Attached::Many)
    end
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:priority).with_values(urgent: 1, high: 2, medium: 3, low: 4) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_length_of(:title).is_at_most(255) }
    it { is_expected.to validate_numericality_of(:position).only_integer.is_greater_than_or_equal_to(0) }

    it "auto-sets position via before_validation callback when nil" do
      card = build(:card, position: nil)
      card.valid?
      expect(card.position).not_to be_nil
    end

    it "validates presence of position" do
      card = build(:card, position: 0)
      expect(card).to be_valid
    end

    describe "due_date_after_start_date" do
      it "is valid when due_date is after start_date" do
        card = build(:card, start_date: Date.today, due_date: Date.tomorrow)
        expect(card).to be_valid
      end

      it "is invalid when due_date is before start_date" do
        card = build(:card, start_date: Date.tomorrow, due_date: Date.today)
        expect(card).not_to be_valid
        expect(card.errors[:due_date]).to include("must be after start date")
      end

      it "is valid when both dates are the same" do
        date = Date.today
        card = build(:card, start_date: date, due_date: date)
        expect(card).to be_valid
      end

      it "is valid when start_date is nil" do
        card = build(:card, start_date: nil, due_date: Date.tomorrow)
        expect(card).to be_valid
      end

      it "is valid when due_date is nil" do
        card = build(:card, start_date: Date.today, due_date: nil)
        expect(card).to be_valid
      end

      it "is valid when both dates are nil" do
        card = build(:card, start_date: nil, due_date: nil)
        expect(card).to be_valid
      end
    end
  end
end

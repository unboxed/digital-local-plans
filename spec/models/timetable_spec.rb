# frozen_string_literal: true

require "rails_helper"

RSpec.describe Timetable, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:organisation) }
    it { is_expected.to have_many(:timetable_events).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:status) }

    context "when in draft state" do
      subject { build(:timetable, status: :draft) }

      it { is_expected.not_to validate_presence_of(:name) }
      it { is_expected.not_to validate_presence_of(:local_planning_authorities) }
      it { is_expected.not_to validate_presence_of(:dataset) }
      it { is_expected.not_to validate_presence_of(:description) }
      it { is_expected.not_to validate_presence_of(:period_start_year) }
      it { is_expected.not_to validate_presence_of(:period_end_year) }
      it { is_expected.not_to validate_presence_of(:documentation_url) }
      it { is_expected.not_to validate_presence_of(:document_url) }
      it { is_expected.not_to validate_presence_of(:entry_date) }
      it { is_expected.not_to validate_presence_of(:required_housing) }
      it { is_expected.not_to validate_presence_of(:reference) }
    end

    context "when in published state" do
      subject { build(:timetable, status: :published) }

      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_presence_of(:local_planning_authorities) }
      it { is_expected.to validate_presence_of(:description) }
      it { is_expected.to validate_presence_of(:period_start_year) }
      it { is_expected.to validate_presence_of(:period_end_year) }
      it { is_expected.to validate_presence_of(:documentation_url) }
      it { is_expected.to validate_presence_of(:document_url) }
      it { is_expected.to validate_presence_of(:entry_date) }
      it { is_expected.to validate_presence_of(:required_housing) }
      it { is_expected.to validate_presence_of(:reference) }
    end
  end

  describe "enums" do
    it {
      is_expected.to define_enum_for(:status)
        .with_values(draft: "draft", published: "published")
        .backed_by_column_of_type(:string)
    }
  end

  describe ".upcoming" do
    let(:organisation) { create(:organisation) }

    let!(:past_timetable) do
      create(:timetable, organisation:, period_start_year: 17.years.ago.year, period_end_year: 2.years.ago.year)
    end
    let!(:near_future_timetable) do
      create(:timetable, organisation:, period_start_year: Date.current.year, period_end_year: 5.years.from_now.year)
    end
    let!(:distant_future_timetable) do
      create(:timetable, organisation:, period_start_year: Date.current.year, period_end_year: 10.years.from_now.year)
    end

    subject(:upcoming_timetables) { described_class.upcoming }

    it "returns timetables with a period_end_year in the future ordered by period_end_year" do
      expect(upcoming_timetables).to eq([near_future_timetable, distant_future_timetable])
    end

    it "excludes past timetables" do
      expect(upcoming_timetables).not_to include(past_timetable)
    end
  end

  describe "milestone gap validation" do
    let(:message) { "End Scoping Consultation should come at least 21 days after Start Scoping Consultation" }
    let(:timetable) { create(:timetable, :with_required_events) }

    before do
      timetable.timetable_events.find_by!(plan_event: "scoping-consultation-start").update!(event_date: Date.new(2030, 11, 1))
      timetable.timetable_events.find_by!(plan_event: "scoping-consultation-end").update!(event_date: Date.new(2030, 11, 4))
      timetable.timetable_events.reload
    end

    it "adds a warning, not an error, when draft" do
      timetable.status = :draft
      timetable.valid?(:update)

      expect(timetable.errors.full_messages).not_to include(message)
      expect(timetable.warnings.map(&:message)).to include(message)
    end

    it "adds an error when published" do
      timetable.status = :published
      timetable.valid?(:update)

      expect(timetable.errors.full_messages).to include(message)
      expect(timetable.warnings).to be_empty
    end
  end

  describe "non-working day validation" do
    let(:timetable) { create(:timetable, :with_required_events) }

    it "adds a warning, not an error, when an event is on a weekend" do
      timetable.timetable_events.find_by!(plan_event: "scoping-consultation-start").update!(event_date: Date.new(2030, 11, 2))
      timetable.timetable_events.reload
      timetable.valid?(:update)

      expect(timetable.errors).to be_empty
      expect(timetable.warnings.map(&:message)).to include("Start Scoping Consultation is on a weekend")
    end
  end
end

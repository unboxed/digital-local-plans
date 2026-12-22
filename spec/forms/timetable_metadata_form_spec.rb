# frozen_string_literal: true

require "rails_helper"

RSpec.describe TimetableMetadataForm, type: :model do
  subject(:form) { described_class.new(valid_attributes) }

  let(:valid_attributes) do
    {
      reference: "LP-101",
      name: "Local plan",
      description: "This is my local plan",
      local_planning_authorities: "Example Council",
      period_start_year: "2030",
      period_end_year: "2045",
      documentation_url: "https://example.com/documentation",
      document_url: "https://example.com/document.pdf",
      notes: "These are my notes"
    }
  end

  describe "validations" do
    it { is_expected.to be_valid }

    it { is_expected.to validate_presence_of(:reference).with_message("Enter a reference") }
    it { is_expected.to validate_presence_of(:name).with_message("Enter a name") }

    context "when the period years are blank" do
      let(:form) { described_class.new(valid_attributes.merge(period_start_year: nil, period_end_year: nil)) }

      it "is valid" do
        expect(form).to be_valid
      end
    end

    context "when the period years are outside 2010 to 2100" do
      let(:form) { described_class.new(valid_attributes.merge(period_start_year: "2009", period_end_year: "2101")) }

      it "is invalid and adds an error to both years" do
        expect(form).to be_invalid
        expect(form.errors[:period_start_year]).to include("Enter a year between 2010 and 2100, for example 2024")
        expect(form.errors[:period_end_year]).to include("Enter a year between 2010 and 2100, for example 2024")
      end
    end

    describe "#end_year_not_before_start_year" do
      context "when the end year is before the start year" do
        let(:form) { described_class.new(valid_attributes.merge(period_start_year: "2045", period_end_year: "2044")) }

        it "is invalid and adds an error" do
          expect(form).to be_invalid
          expect(form.errors[:period_end_year]).to include("Plan period end year must be the same as or after the start year")
        end
      end

      context "when the end year is the same as the start year" do
        let(:form) { described_class.new(valid_attributes.merge(period_start_year: "2045", period_end_year: "2045")) }

        it "is valid" do
          expect(form).to be_valid
        end
      end
    end

    describe "#end_year_in_future" do
      context "when the end year is the current year" do
        let(:form) do
          described_class.new(valid_attributes.merge(period_start_year: "2015", period_end_year: Date.current.year))
        end

        it "is invalid and adds an error" do
          expect(form).to be_invalid
          expect(form.errors[:period_end_year]).to include("Plan period end year must be in the future")
        end
      end
    end
  end

  describe ".build_from_timetable" do
    subject(:built_form) { described_class.build_from_timetable(timetable) }

    context "when there is a timetable" do
      let(:timetable) { double("Timetable", form_attributes) }
      let(:form_attributes) { valid_attributes.merge(period_start_year: 2030, period_end_year: 2045) }

      it "initializes the form with attributes extracted from the timetable" do
        expect(built_form.attributes).to eq(form_attributes.stringify_keys)
      end
    end

    context "when the timetable is nil" do
      let(:timetable) { nil }

      it "initializes a blank form" do
        expect(built_form.attributes.values).to all(be_nil)
      end
    end
  end

  describe "#save" do
    let(:timetable) { instance_double(Timetable, id: 1) }

    context "when the form is valid" do
      before { allow(timetable).to receive_messages(assign_attributes: nil, save: true) }

      it "updates the timetable and returns true" do
        expect(timetable).to receive(:assign_attributes).with(form.attributes)
        expect(timetable).to receive(:save).and_return(true)

        expect(form.save(timetable)).to be(true)
      end

      context "and another timetable already has the reference" do
        let(:relation) { double("relation") }
        let(:other_timetables) { double("other_timetables", exists?: true) }

        before do
          allow(Timetable).to receive(:where).and_return(relation)
          allow(relation).to receive(:not).with(id: timetable.id).and_return(other_timetables)
        end

        it "returns false and adds the error to the form" do
          expect(timetable).not_to receive(:save)
          expect(form.save(timetable)).to be(false)
          expect(form.errors[:reference]).to include("Enter a unique reference")
        end
      end

      context "and the timetable fails to save" do
        let(:timetable_errors) { ActiveModel::Errors.new(timetable) }

        before do
          timetable_errors.add(:base, "Something is wrong with the timetable")
          allow(timetable).to receive_messages(save: false, errors: timetable_errors)
        end

        it "returns false and adds the timetable's errors to the form" do
          expect(form.save(timetable)).to be(false)
          expect(form.errors[:base]).to include("Something is wrong with the timetable")
        end
      end
    end

    context "when the form is invalid" do
      let(:form) { described_class.new(valid_attributes.merge(reference: nil)) }

      it "returns false and does not update the timetable" do
        expect(timetable).not_to receive(:assign_attributes)
        expect(timetable).not_to receive(:save)
        expect(form.save(timetable)).to be(false)
      end
    end
  end
end

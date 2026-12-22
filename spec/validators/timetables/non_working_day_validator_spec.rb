# frozen_string_literal: true

require "rails_helper"

RSpec.describe Timetables::NonWorkingDayValidator, type: :validator do
  let(:timetable) { create(:timetable, :with_required_events) }

  describe "#validate" do
    before do
      timetable.timetable_events.where(plan_event: "scoping-consultation-start").update!(event_date:)
      described_class.new.validate(timetable)
    end

    context "when an event is on a weekend" do
      let(:event_date) { Date.new(2030, 11, 2) }

      it "adds a warning" do
        expect(timetable.warnings.map(&:message)).to contain_exactly("Start Scoping Consultation is on a weekend")
      end
    end

    context "when an event is on a bank holiday" do
      let(:event_date) { Date.new(2030, 12, 25) }

      it "adds a warning" do
        expect(timetable.warnings.map(&:message)).to contain_exactly("Start Scoping Consultation is on a bank holiday")
      end
    end

    context "when an event is on a substitute bank holiday" do
      let(:event_date) { Date.new(2027, 12, 27) }

      it "adds a warning" do
        expect(timetable.warnings.map(&:message)).to contain_exactly("Start Scoping Consultation is on a bank holiday")
      end
    end

    context "when an event is on a bank holiday in Scotland only" do
      let(:event_date) { Date.new(2030, 1, 2) }

      it "adds no warnings" do
        expect(timetable.warnings).to be_empty
      end
    end

    context "when an event is on a working day" do
      let(:event_date) { Date.new(2030, 11, 1) }

      it "adds no warnings" do
        expect(timetable.warnings).to be_empty
      end
    end
  end
end

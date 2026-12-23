# frozen_string_literal: true

module Timetables
  class NonWorkingDayValidator < ActiveModel::Validator
    Warning = Data.define(:plan_event, :milestone_name, :reason) do
      def message
        I18n.t(reason, scope: "timetables.warnings.non_working_day", milestone_name:)
      end
    end

    def validate(timetable)
      timetable.timetable_events.each do |event|
        reason = non_working_reason(event.event_date)
        next if reason.nil?

        timetable.warnings << Warning.new(
          plan_event: event.plan_event,
          milestone_name: event.milestone_name.titleize,
          reason:
        )
      end
    end

    private

    def non_working_reason(date)
      return if date.nil?
      return :weekend if date.on_weekend?

      :bank_holiday if Holidays.on(date, :gb_eng, :observed).any?
    end
  end
end

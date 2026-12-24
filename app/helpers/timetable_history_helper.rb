# frozen_string_literal: true

module TimetableHistoryHelper
  def event_date_change(audit)
    from, to = audit.audited_changes["event_date"].map { |date| date.presence&.to_date&.strftime("%-d %B %Y") }

    if from.nil?
      "Planned date set to #{to}"
    elsif to.nil?
      "Planned date removed (was #{from})"
    else
      "Planned date changed from #{from} to #{to}"
    end
  end
end

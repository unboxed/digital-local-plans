# frozen_string_literal: true

class EditTimetableEventForm
  include ActiveModel::Model

  attr_accessor :event_date_day, :event_date_month, :event_date_year,
    :actual_date_day, :actual_date_month, :actual_date_year,
    :entry_date_day, :entry_date_month, :entry_date_year,
    :reference, :notes, :warnings_confirmed

  validates :reference, presence: {message: "Enter a reference"}

  validate :validate_event_date
  validate :validate_entry_date
  validate :validate_actual_date
  validate :validate_future_and_max_dates
  validate :validate_reference_is_unique

  def self.build_from_event(event)
    new(
      reference: event.reference,
      notes: event.notes,
      event_date_day: event.event_date&.day,
      event_date_month: event.event_date&.month,
      event_date_year: event.event_date&.year,
      actual_date_day: event.actual_date&.day,
      actual_date_month: event.actual_date&.month,
      actual_date_year: event.actual_date&.year,
      entry_date_day: event.entry_date&.day,
      entry_date_month: event.entry_date&.month,
      entry_date_year: event.entry_date&.year
    )
  end

  def save(event)
    @event = event
    return false if invalid?

    ActiveRecord::Base.transaction do
      event.update!(reference:, notes:, event_date:, actual_date:, entry_date:)

      timetable = event.timetable
      timetable.timetable_events.reload
      timetable.valid?

      timetable.errors.where(:base).each do |error|
        errors.add(:base, error.message) if relevant_to?(event, error.options)
      end

      if timetable.errors.empty?
        @warnings = timetable.warnings.select { |warning| relevant_to?(event, warning.to_h) }.map(&:message)
      end

      raise ActiveRecord::Rollback if blocked?
    end

    !blocked?
  end

  def event_date
    parse_date(event_date_year, event_date_month, event_date_day)
  end

  def actual_date
    parse_date(actual_date_year, actual_date_month, actual_date_day)
  end

  def entry_date
    parse_date(entry_date_year, entry_date_month, entry_date_day)
  end

  def warnings
    @warnings ||= []
  end

  private

  def blocked?
    errors.any? || (warnings.any? && warnings_confirmed != "true")
  end

  def relevant_to?(event, details)
    details.values_at(:plan_event, :from_key, :to_key).include?(event.plan_event)
  end

  def parse_date(year, month, day)
    return nil if year.blank? || month.blank? || day.blank?

    Date.new(year.to_i, month.to_i, day.to_i)
  rescue ArgumentError
    nil
  end

  def validate_event_date
    if event_date_day.blank? || event_date_month.blank? || event_date_year.blank?
      errors.add(:event_date, :blank)
    elsif event_date.nil?
      errors.add(:event_date, :invalid)
    end
  end

  def validate_actual_date
    return if actual_date_day.blank? && actual_date_month.blank? && actual_date_year.blank?

    if actual_date.nil?
      errors.add(:actual_date, :invalid)
    end
  end

  def validate_entry_date
    if entry_date_day.blank? || entry_date_month.blank? || entry_date_year.blank?
      errors.add(:entry_date, :blank)
    elsif entry_date.nil?
      errors.add(:entry_date, :invalid)
    end
  end

  def validate_future_and_max_dates
    date = event_date
    return unless date.is_a?(Date)

    if date < Date.current
      errors.add(:event_date, :not_in_future)
    end

    if date.year > 2050
      errors.add(:event_date, :too_far_in_future)
    end
  end

  def validate_reference_is_unique
    return if reference.blank? || @event.nil?

    if TimetableEvent.where.not(id: @event.id).exists?(reference:)
      errors.add(:reference, "Enter a unique reference")
    end
  end
end

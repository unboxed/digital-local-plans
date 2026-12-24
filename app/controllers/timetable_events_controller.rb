# frozen_string_literal: true

class TimetableEventsController < ApplicationController
  before_action :set_timetable_event
  before_action :set_event_name, only: %i[edit update]

  STATUSES = {
    "draft" => {text: "In progress", colour: "green"}
  }.freeze

  def edit
    @event_form = EditTimetableEventForm.build_from_event(@timetable_event)
    @status = status
    @milestones = [@timetable_event.previous_milestone, @timetable_event.next_milestone].compact
    @audits = Audited::Audit
      .where(auditable_type: "TimetableEvent", auditable_id: @timetable_event.id, action: "update")
      .includes(:user, :auditable)
      .order(created_at: :desc)
      .select { |audit| audit.audited_changes.key?("event_date") }
      .first(10)
  end

  def update
    @event_form = EditTimetableEventForm.new(timetable_event_params)

    if @event_form.save(@timetable_event)
      redirect_to timetables_path(current_organisation.current_timetable)
      flash[:success] = "#{@event_name} updated"
    else
      flash.now[:warning] = ["Some dates do not meet requirements", @event_form.warnings.join(" ")] if @event_form.warnings.any?
      @status = status
      @milestones = [@timetable_event.previous_milestone, @timetable_event.next_milestone].compact
      render :edit, status: :unprocessable_content
    end
  end

  private

  def status
    STATUSES.fetch(@timetable_event.status)
  end

  def set_timetable_event
    @timetable_event = current_organisation.current_timetable.timetable_events.find(params[:id])
  end

  def set_event_name
    @event_name = @timetable_event.milestone_name
  end

  def timetable_event_params
    permitted = params.expect(
      edit_timetable_event_form: [
        :reference,
        :notes,
        :warnings_confirmed,
        :"event_date(1i)", :"event_date(2i)", :"event_date(3i)",
        :"actual_date(1i)", :"actual_date(2i)", :"actual_date(3i)",
        :"entry_date(1i)", :"entry_date(2i)", :"entry_date(3i)"
      ]
    )

    permitted.transform_keys { |key| date_field_to_attribute(key) }
  end
end

# frozen_string_literal: true

class Timetable < ApplicationRecord
  before_validation { warnings.clear }
  before_validation :set_default_dataset

  belongs_to :organisation
  has_many :timetable_events, dependent: :destroy

  audited
  has_associated_audits

  enum :status, {
    draft: "draft",
    published: "published"
  }, default: "draft"

  validates_with Timetables::MilestoneGapValidator, on: :update, unless: :draft?
  validates_with Timetables::MilestoneGapValidator, warning: true, on: :update, if: :draft?

  validates_with Timetables::MilestoneChronologyValidator, on: :update
  validates_with Timetables::NonWorkingDayValidator, on: :update

  validates :status, presence: true

  with_options unless: :draft? do
    validates :name, :local_planning_authorities, :dataset, :description,
      :period_start_year, :period_end_year, :documentation_url,
      :document_url, :entry_date, :required_housing, :reference,
      presence: true
  end

  scope :upcoming, -> { where(period_end_year: Date.current.year..).order(:period_end_year) }

  def warnings
    @warnings ||= []
  end

  def set_default_dataset
    self.dataset = "local-plan"
  end
end

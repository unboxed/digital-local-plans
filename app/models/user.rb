# frozen_string_literal: true

class User < ApplicationRecord
  belongs_to :organisation

  validates :organisation_id, presence: {message: "Select your organisation"}
  validates :organisation, presence: true, if: :organisation_id?

  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable, :validatable

  scope :pending_approval, -> { where(approved_at: nil) }

  def approved?
    approved_at.present?
  end

  def approve!
    update!(approved_at: Time.current)
  end

  # Devise: block sign-in until approved
  def active_for_authentication?
    super && approved?
  end

  def inactive_message
    approved? ? super : :not_approved
  end
end

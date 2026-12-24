# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  protected

  # Users who aren't approved can't sign in, so we send them to the sign-in page
  # where the "sent for approval" message is displayed
  def after_inactive_sign_up_path_for(_resource)
    new_user_session_path
  end
end

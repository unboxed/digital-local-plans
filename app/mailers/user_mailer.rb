# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def account_approved
    @user = params[:user]
    # Devise's protected method: stores the hashed token and returns the raw one for the link.
    # Generated here, not in the controller, so the raw token never sits in the job queue.
    @token = @user.send(:set_reset_password_token)

    mail(to: @user.email, subject: "Your account has been approved")
  end
end

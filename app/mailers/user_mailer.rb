# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def account_approved
    @user = params[:user]
    @token = params[:token]

    mail(to: @user.email, subject: "Your account has been approved")
  end
end

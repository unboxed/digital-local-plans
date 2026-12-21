# frozen_string_literal: true

module DlpAdmin
  class AccountRequestsController < ApplicationController
    def index
      @users = ::User.pending_approval.includes(:organisation).order(:created_at)
    end

    def approve
      user = ::User.pending_approval.find(params[:id])
      user.approve!

      # Devise's protected method: stores the hashed token and returns the raw one for the link
      token = user.send(:set_reset_password_token)
      ::UserMailer.with(user:, token:).account_approved.deliver_later

      redirect_to account_requests_path, notice: "#{user.email} has been approved and sent a link to set their password"
    end
  end
end

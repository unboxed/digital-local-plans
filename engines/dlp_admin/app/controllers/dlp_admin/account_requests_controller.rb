# frozen_string_literal: true

module DlpAdmin
  class AccountRequestsController < ApplicationController
    def index
      @users = ::User.pending_approval.includes(:organisation).order(:created_at)
    end

    def approve
      user = ::User.pending_approval.find(params[:id])
      user.approve!
      ::UserMailer.with(user:).account_approved.deliver_later

      redirect_to account_requests_path,
        flash: {success: "#{user.email} has been approved and sent a link to set their password"}
    end
  end
end

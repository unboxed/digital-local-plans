# frozen_string_literal: true

module DlpAdmin
  class UsersController < ApplicationController
    before_action :set_user, only: %i[grant_admin revoke_admin]

    def index
      @users = ::User.where.not(approved_at: nil).includes(:organisation).order(:email)
    end

    def grant_admin
      @user.update!(admin: true)

      redirect_to users_path, flash: {success: "#{@user.email} is now an admin"}
    end

    def revoke_admin
      if @user == current_user
        redirect_to users_path, alert: "You can't remove your own admin access"
      else
        @user.update!(admin: false)

        redirect_to users_path, flash: {success: "#{@user.email} is no longer an admin"}
      end
    end

    private

    def set_user
      @user = ::User.where.not(approved_at: nil).find(params[:id])
    end
  end
end

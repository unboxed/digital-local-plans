# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin account requests", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:pending_user) { create(:user, :pending_approval) }

  before { sign_in admin }

  describe "GET /admin/account-requests" do
    it "lists users waiting for approval" do
      approved_user = create(:user)

      get "/admin/account-requests"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(pending_user.email)
      expect(response.body).not_to include(approved_user.email)
    end
  end

  describe "PATCH /admin/account-requests/:id/approve" do
    it "approves the user" do
      patch "/admin/account-requests/#{pending_user.id}/approve"

      expect(pending_user.reload).to be_approved
      expect(response).to redirect_to("/admin/account-requests")
    end

    it "emails the user a link to set their password" do
      expect { patch "/admin/account-requests/#{pending_user.id}/approve" }
        .to have_enqueued_mail(UserMailer, :account_approved)

      expect(pending_user.reload.reset_password_token).to be_present
    end

    it "returns not found for a user who is already approved" do
      approved_user = create(:user)

      patch "/admin/account-requests/#{approved_user.id}/approve"

      expect(response).to have_http_status(:not_found)
    end
  end
end

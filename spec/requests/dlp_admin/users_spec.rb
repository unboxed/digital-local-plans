# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin users", type: :request do
  let(:admin) { create(:user, :admin) }

  before { sign_in admin }

  describe "GET /admin/users" do
    it "lists approved users only" do
      approved_user = create(:user)
      pending_user = create(:user, :pending_approval)

      get "/admin/users"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(approved_user.email)
      expect(response.body).not_to include(pending_user.email)
    end
  end

  describe "PATCH /admin/users/:id/grant-admin" do
    it "makes the user an admin" do
      user = create(:user)

      patch "/admin/users/#{user.id}/grant-admin"

      expect(user.reload).to be_admin
      expect(response).to redirect_to("/admin/users")
      expect(flash[:success]).to eq("#{user.email} is now an admin")
    end

    it "returns not found for a user who is not approved" do
      user = create(:user, :pending_approval)

      patch "/admin/users/#{user.id}/grant-admin"

      expect(response).to have_http_status(:not_found)
      expect(user.reload).not_to be_admin
    end
  end

  describe "PATCH /admin/users/:id/revoke-admin" do
    it "removes admin access from another user" do
      other_admin = create(:user, :admin)

      patch "/admin/users/#{other_admin.id}/revoke-admin"

      expect(other_admin.reload).not_to be_admin
      expect(response).to redirect_to("/admin/users")
      expect(flash[:success]).to eq("#{other_admin.email} is no longer an admin")
    end

    it "does not let an admin remove their own access" do
      patch "/admin/users/#{admin.id}/revoke-admin"

      expect(admin.reload).to be_admin
      expect(response).to redirect_to("/admin/users")
      expect(flash[:alert]).to eq("You can't remove your own admin access")
    end
  end
end

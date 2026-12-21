# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Account requests", type: :request do
  let(:organisation) { create(:organisation) }

  describe "GET /users/sign_up" do
    it "asks for organisation and email only" do
      get "/users/sign_up"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Request an account")
      expect(response.body).not_to include('type="password"')
    end
  end

  describe "POST /users" do
    it "creates a user waiting for approval, without a password" do
      expect {
        post "/users", params: {user: {organisation_id: organisation.id, email: "new@example.gov.uk"}}
      }.to change(User, :count).by(1)

      user = User.find_by!(email: "new@example.gov.uk")
      expect(user).not_to be_approved
      expect(user.encrypted_password).to be_blank
    end

    it "redirects to sign in without signing the user in" do
      post "/users", params: {user: {organisation_id: organisation.id, email: "new@example.gov.uk"}}

      expect(response).to redirect_to("/users/sign_in")
      expect(flash[:notice]).to eq(I18n.t("devise.registrations.signed_up_but_not_approved"))
    end

    it "ignores a password if one is sent" do
      post "/users", params: {
        user: {
          organisation_id: organisation.id,
          email: "new@example.gov.uk",
          password: "password123",
          password_confirmation: "password123"
        }
      }

      expect(User.find_by!(email: "new@example.gov.uk").encrypted_password).to be_blank
    end

    it "does not create a user without an organisation" do
      expect {
        post "/users", params: {user: {email: "new@example.gov.uk"}}
      }.not_to change(User, :count)

      expect(response.body).to include("Select your organisation")
    end
  end
end

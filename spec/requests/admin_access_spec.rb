# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin access", type: :request do
  ["/admin", "/jobs"].each do |path|
    describe "GET #{path}" do
      context "when not signed in" do
        it "redirects to sign in" do
          get path

          expect(response).to redirect_to("/users/sign_in")
        end
      end

      context "when signed in as a user who is not an admin" do
        it "returns not found" do
          sign_in create(:user)

          get path

          expect(response).to have_http_status(:not_found)
        end
      end

      context "when signed in as an admin" do
        it "allows access" do
          sign_in create(:user, :admin)

          get path

          expect(response).to have_http_status(:ok)
        end
      end
    end
  end
end

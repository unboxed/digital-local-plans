# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Organisations", type: :request do
  include ActiveJob::TestHelper

  before { sign_in create(:user, :admin) }

  describe "GET /admin/organisations" do
    it "lists organisations" do
      Organisation.create!(name: "New Forest District Council", reference: "local-authority:NEW")

      get dlp_admin.organisations_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New Forest District Council")
    end
  end

  describe "POST /admin/organisations/import" do
    it "queues the import job and redirects" do
      expect { post dlp_admin.import_organisations_path }
        .to have_enqueued_job(ImportOrganisationsJob)

      expect(response).to redirect_to(dlp_admin.organisations_path)
    end
  end
end

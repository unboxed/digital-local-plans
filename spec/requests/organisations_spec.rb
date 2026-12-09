# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Organisations", type: :request do
  include ActiveJob::TestHelper

  describe "GET /organisations" do
    it "lists organisations" do
      Organisation.create!(name: "New Forest District Council", reference: "local-authority:NEW")

      get organisations_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New Forest District Council")
    end
  end

  describe "POST /organisations/import" do
    it "queues the import job and redirects" do
      expect { post import_organisations_path }
        .to have_enqueued_job(ImportOrganisationsJob)

      expect(response).to redirect_to(organisations_path)
    end
  end
end

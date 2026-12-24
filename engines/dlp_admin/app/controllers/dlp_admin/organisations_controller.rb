# frozen_string_literal: true

module DlpAdmin
  class OrganisationsController < ApplicationController
    def index
      @organisations = Organisation.order(:name)
      @active_count = Organisation.active.count
      @last_updated_at = Organisation.maximum(:updated_at)
    end

    def import
      ImportOrganisationsJob.perform_later
      redirect_to organisations_path, notice: "Import queued. Refresh in a minute to see the results."
    end
  end
end

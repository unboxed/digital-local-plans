# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "no-reply@digital-local-plan.services")
  default "X-SES-CONFIGURATION-SET" => ENV["SES_CONFIGURATION_SET"] if ENV["SES_CONFIGURATION_SET"]
  layout "mailer"
end

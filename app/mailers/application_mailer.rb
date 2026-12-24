# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: -> { Devise.mailer_sender }
  default "X-SES-CONFIGURATION-SET" => ENV["SES_CONFIGURATION_SET"] if ENV["SES_CONFIGURATION_SET"]
  layout "mailer"
end

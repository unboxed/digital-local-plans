# frozen_string_literal: true

require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  describe "#account_approved" do
    let(:user) { create(:user) }
    let(:mail) { described_class.with(user:).account_approved }

    it "is sent to the user" do
      expect(mail.to).to eq([user.email])
      expect(mail.subject).to eq("Your account has been approved")
    end

    it "includes a link to set a password" do
      expect(mail.body.encoded).to include("reset_password_token=")
    end

    it "stores a reset password token for the user" do
      mail.deliver_now

      expect(user.reload.reset_password_token).to be_present
    end
  end
end

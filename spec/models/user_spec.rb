# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:organisation) }
  end

  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_presence_of(:organisation_id).with_message("Select your organisation") }
  end

  describe "default organisation" do
    it "defaults to the 'Unboxed' organisation on initialization" do
      user = build(:user)
      expect(user.organisation).to be_present
      expect(user.organisation.name).to eq("Unboxed")
      expect(user.organisation.email).to eq("dlp@unboxed.co")
    end

    it "allows overriding with a custom organisation" do
      specific_lpa = build(:organisation, name: "Specific LPA")
      user = build(:user, organisation: specific_lpa)

      expect(user.organisation).to eq(specific_lpa)
    end
  end

  describe "approval" do
    let(:pending_user) { create(:user, :pending_approval) }
    let(:approved_user) { create(:user) }

    describe "#approved?" do
      it "is false when approved_at is not set" do
        expect(pending_user).not_to be_approved
      end

      it "is true when approved_at is set" do
        expect(approved_user).to be_approved
      end
    end

    describe "#approve!" do
      it "sets approved_at to the current time" do
        freeze_time do
          pending_user.approve!

          expect(pending_user.reload.approved_at).to eq(Time.current)
        end
      end
    end

    describe "#active_for_authentication?" do
      it "is false for a user who is not approved" do
        expect(pending_user.active_for_authentication?).to be(false)
      end

      it "is true for an approved user" do
        expect(approved_user.active_for_authentication?).to be(true)
      end
    end

    describe "#inactive_message" do
      it "is :not_approved for a user who is not approved" do
        expect(pending_user.inactive_message).to eq(:not_approved)
      end

      it "falls back to Devise's default for an approved user" do
        expect(approved_user.inactive_message).to eq(:inactive)
      end
    end

    describe ".pending_approval" do
      it "returns only users who are not approved" do
        pending_user
        approved_user

        expect(described_class.pending_approval).to contain_exactly(pending_user)
      end
    end
  end

  describe "password" do
    let(:organisation) { create(:organisation) }

    it "is not required for an account request" do
      user = described_class.new(email: "request@example.gov.uk", organisation:)

      expect(user).to be_valid
    end

    it "is validated once one is being set" do
      user = create(:user, :pending_approval, password: nil, organisation:)
      user.password = "short"
      user.password_confirmation = "short"

      expect(user).not_to be_valid
      expect(user.errors[:password]).to be_present
    end

    it "rejects a blank password when one is being set" do
      user = create(:user, :pending_approval, password: nil, organisation:)
      user.password = ""
      user.password_confirmation = ""

      expect(user).not_to be_valid
      expect(user.errors[:password]).to be_present
    end
  end
end

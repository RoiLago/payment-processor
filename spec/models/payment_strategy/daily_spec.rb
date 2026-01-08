# frozen_string_literal: true

require "rails_helper"

RSpec.describe PaymentStrategy::Daily do
  subject(:strategy) { described_class.new(merchant, date) }

  let(:date) { Date.new(2023, 11, 7) }
  let(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "daily_merchant",
      email: "daily@example.com",
      live_on: Date.new(2023,1,1),
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 0
    )
  end

  describe "#payable?" do
    it "is always payable" do
      expect(strategy.payable?).to be(true)
    end
  end

  describe "#disbursement_period" do
    it "returns only the given date" do
      expect(strategy.disbursement_period).to eq(date..date)
    end
  end
end

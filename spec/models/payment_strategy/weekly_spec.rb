require "rails_helper"

RSpec.describe PaymentStrategy::Weekly do
  subject(:strategy) { described_class.new(merchant, date) }

  let(:date) { Date.new(2023, 11, 8) }
  let(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a63",
      reference: "weekly_merchant",
      email: "weekly@example.com",
      live_on: live_on,
      disbursement_frequency: DisbursementFrequency::WEEKLY,
      minimum_monthly_fee: 0
    )
  end

  context "when weekday matches live_on" do
    let(:live_on) { Date.new(2023, 11, 1) }

    describe "#payable?" do
      it "is payable" do
        expect(strategy.payable?).to be(true)
      end
    end

    describe "#disbursement_period" do
      it "returns the previous 7 days including the given date" do
        expect(strategy.disbursement_period).to eq((date - 6)..date)
      end
    end
  end

  context "when merchant's live_on does not match day of week" do
    let(:live_on) { Date.new(2023, 11, 2) }

    it "is not payable" do
      strategy = described_class.new(merchant, date)
      expect(strategy.payable?).to be false
    end
  end
end

require "rails_helper"

RSpec.describe PaymentEligibility do
  let(:date) { Date.new(2023, 11, 7) }

  describe "strategy selection and behavior" do
    context "when disbursement_frequency is DAILY" do
      let!(:merchant) do
        Merchant.create!(
          external_id: "1",
          reference: "M-DAILY",
          email: "daily@test.com",
          live_on: Date.new(2023, 11, 1),
          disbursement_frequency: DisbursementFrequency::DAILY,
          minimum_monthly_fee: 0
        )
      end

      subject(:eligibility) { described_class.new(merchant, date) }

      it "uses the Daily strategy" do
        expect(eligibility.send(:strategy))
          .to be_a(PaymentStrategy::Daily)
      end
    end

    context "when disbursement_frequency is WEEKLY" do
      let!(:merchant) do
        Merchant.create!(
          external_id: "2",
          reference: "M-WEEKLY",
          email: "weekly@test.com",
          live_on: Date.new(2023, 11, 7),
          disbursement_frequency: DisbursementFrequency::WEEKLY,
          minimum_monthly_fee: 0
        )
      end

      subject(:eligibility) { described_class.new(merchant, date) }

      it "uses the Weekly strategy" do
        expect(eligibility.send(:strategy))
          .to be_a(PaymentStrategy::Weekly)
      end
    end

    context "when disbursement_frequency is unsupported" do
      let(:merchant) do
        merchant = Merchant.new(
          external_id: "3",
          reference: "invalid_merchant",
          email: "unsupported@test.com",
          live_on: Date.new(2023, 11, 1),
          disbursement_frequency: "MONTHLY",
          minimum_monthly_fee: 0
        )
        merchant.save!(validate: false)
        merchant
      end

      subject(:eligibility) { described_class.new(merchant, date) }

      it "does not assign a strategy" do
        expect(eligibility.send(:strategy)).to be_nil
      end

      it "is not payable" do
        expect(eligibility.payable?).to be(false)
      end

      it "returns nil disbursement period" do
        expect(eligibility.disbursement_period).to be_nil
      end
    end
  end
end

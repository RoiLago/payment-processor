require "rails_helper"

RSpec.describe PeriodicFee, type: :model do
  describe "associations" do
    it "belongs to a merchant" do
      merchant = Merchant.create!(
        external_id: '1',
        reference: "M001",
        email: "merchant@example.com",
        live_on: Date.today,
        disbursement_frequency: DisbursementFrequency::DAILY,
        minimum_monthly_fee: 10.0
      )
      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: FeeFrequency::MONTHLY,
        amount: 100.0,
        period_start: Date.today.beginning_of_month,
        period_end: Date.today.end_of_month
      )
      expect(fee.merchant).to eq(merchant)
    end
  end

  describe "validations" do
    let(:merchant) do
      Merchant.create!(
        external_id: '2',
        reference: "M001",
        email: "merchant@example.com",
        live_on: Date.today,
        disbursement_frequency: DisbursementFrequency::DAILY,
        minimum_monthly_fee: 10.0
      )
    end

    it "is valid with valid attributes" do
      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: FeeFrequency::MONTHLY,
        amount: 100.0,
        period_start: Date.today.beginning_of_month,
        period_end: Date.today.end_of_month
      )

      expect(fee).to be_valid
    end

    it "requires a frequency" do
      fee = PeriodicFee.new(
        merchant: merchant,
        amount: 100.0,
        period_start: Date.today.beginning_of_month,
        period_end: Date.today.end_of_month
      )
      expect(fee).not_to be_valid
      expect(fee.errors[:frequency]).to include("can't be blank")
    end

    it "requires frequency to be included in FREQUENCIES" do
      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: "RANDOM",
        amount: 100.0,
        period_start: Date.today.beginning_of_month,
        period_end: Date.today.end_of_month
      )
      expect(fee).not_to be_valid
      expect(fee.errors[:frequency]).to include("is not included in the list")
    end

    it "requires amount" do
      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: FeeFrequency::MONTHLY,
        period_start: Date.today.beginning_of_month,
        period_end: Date.today.end_of_month
      )
      expect(fee).not_to be_valid
      expect(fee.errors[:amount]).to include("can't be blank")
    end

    it "requires period_start and period_end" do
      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: FeeFrequency::MONTHLY,
        amount: 100.0
      )
      expect(fee).not_to be_valid
      expect(fee.errors[:period_start]).to include("can't be blank")
      expect(fee.errors[:period_end]).to include("can't be blank")
    end

    it "requires period_end to be >= period_start" do
      period_start = Date.today

      fee = PeriodicFee.new(
        merchant: merchant,
        frequency: FeeFrequency::MONTHLY,
        amount: 100.0,
        period_start: period_start,
        period_end: Date.yesterday
      )
      expect(fee).not_to be_valid
      expect(fee.errors[:period_end]).to include("must be greater than or equal to #{period_start}")
    end
  end
end

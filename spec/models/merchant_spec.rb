require "rails_helper"

RSpec.describe Merchant, type: :model do
  subject(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "my_merchant",
      email: "merchant@example.com",
      live_on: Time.now.utc - 1.year,
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 10.0
    )
  end

  let(:payment) do
    Payment.create!(
      merchant: merchant,
      reference: "PAY123",
      amount: 100.0,
      order_date_for_payment: Time.now.utc
    )
  end

  let(:order) do
    Order.create!(
      external_id: "e653f3e14bc4",
      merchant: merchant,
      payment: payment,
      amount: 100.0,
      order_date: Time.now.utc
    )
  end

  describe "validations" do
    it "is valid with valid attributes" do
      expect(merchant).to be_valid
    end

    it "is not valid without external_id" do
      merchant.external_id = nil
      expect(merchant).not_to be_valid
    end

    it "is not valid without a reference" do
      merchant.reference = nil
      expect(merchant).not_to be_valid
    end

    it "is not valid without an email" do
      merchant.email = nil
      expect(merchant).not_to be_valid
    end

    it "is not valid without live_on" do
      merchant.live_on = nil
      expect(merchant).not_to be_valid
    end

    it "is not valid without disbursement_frequency" do
      merchant.disbursement_frequency = nil
      expect(merchant).not_to be_valid
    end

    it "is not valid for disbursement_frequency not included" do
      merchant.disbursement_frequency = "RANDOM"
      expect(merchant).not_to be_valid
    end
  end

  describe "associations" do
    it "has many orders" do
      expect(merchant.orders).to include(order)
    end

    it "has many payments" do
      expect(merchant.payments).to include(payment)
    end
  end
end

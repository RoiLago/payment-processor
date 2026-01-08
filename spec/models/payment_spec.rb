require "rails_helper"

RSpec.describe Payment, type: :model do
  let(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "merchant_pay",
      email: "pay@example.com",
      live_on: Time.now.utc - 1.year,
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 10.0
    )
  end

  let(:order1) { Order.create!(external_id: "e653f3e14bc4", merchant: merchant, amount: 40.0, order_date: Time.now.utc) }
  let(:order2) { Order.create!(external_id: "20b674c93ea6", merchant: merchant, amount: 100.0, order_date: Time.now.utc) }

  subject(:payment) do
    Payment.create!(
      reference: "reference",
      amount: 12.34,
      order_date_for_payment: Time.now.utc,
      merchant: merchant,
      orders: [ order1, order2 ]
    )
  end

  describe "associations" do
    it "belongs to merchant" do
      expect(payment.merchant).to eq(merchant)
    end

    it "has many orders" do
      expect(payment.orders).to include(order1, order2)
    end
  end

  describe "validations" do
    it "is valid with all attributes" do
      expect(payment).to be_valid
    end

    it "has reference" do
      expect(payment.reference).not_to be_nil
    end

    it "is invalid without amount" do
      payment.amount = nil
      expect(payment).not_to be_valid
    end

    it "is invalid without amount" do
      payment.order_date_for_payment = nil
      expect(payment).not_to be_valid
    end
  end
end

# frozen_string_literal: true

require "rails_helper"

RSpec.describe Payment, type: :model do
  let(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "merchant_pay",
      email: "pay@example.com",
      live_on: Time.now.utc - 1.year,
      disbursement_frequency: "DAILY",
      minimum_monthly_fee: 10.0
    )
  end

  let(:order1) { Order.create!(external_id: "e653f3e14bc4", merchant: merchant, amount: 40.0, order_date: Time.now.utc) }
  let(:order2) { Order.create!(external_id: "20b674c93ea6", merchant: merchant, amount: 100.0, order_date: Time.now.utc) }

  subject(:payment) do
    Payment.create!(
      reference: "reference",
      paid_on: Time.now.utc,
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

    it "is invalid without paid_on" do
      payment.paid_on = nil
      expect(payment).not_to be_valid
    end

    it "is invalid without amount" do
      payment.amount = nil
      expect(payment).not_to be_valid
    end

    it "is invalid without fees" do
      payment.fee = nil
      expect(payment).not_to be_valid
    end
  end

  describe "calculations" do
    it "calculates total amount as net paid to merchant" do
      total_orders = order1.amount + order2.amount
      expected_fee = FeeCalculator.calculate(total_orders)
      expected_net = total_orders - expected_fee

      expect(payment.amount).to eq(expected_net)
    end

    it "calculates fees correctly" do
      total_orders = order1.amount + order2.amount
      expected_fee = FeeCalculator.calculate(total_orders)

      expect(payment.fee).to eq(expected_fee)
    end

    it "ensures amount + fees equals total orders" do
      total_orders = order1.amount + order2.amount
      expect(payment.amount + payment.fee).to eq(total_orders)
    end
  end
end

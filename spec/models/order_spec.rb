# frozen_string_literal: true

require "rails_helper"

RSpec.describe Order, type: :model do
  let!(:merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "merchant_orders",
      email: "orders@example.com",
      live_on: Time.now.utc - 1.year,
      disbursement_frequency: "DAILY",
      minimum_monthly_fee: 10.0
    )
  end

  let!(:payment) do
    Payment.create!(
      id: SecureRandom.uuid,
      reference: "reference",
      merchant: merchant,
      paid_on: Time.now.utc,
      amount: 100.0,
      fee: 5.0
    )
  end

  subject(:order) do
    Order.create!(
      external_id: "e653f3e14bc4",
      merchant: merchant,
      payment: nil,
      amount: 50.0,
      order_date: Time.now.utc
    )
  end

  describe "associations" do
    it "belongs to merchant" do
      expect(order.merchant).to eq(merchant)
    end

    it "can belong to a payment" do
      order.update(payment: payment)
      expect(order.payment).to eq(payment)
    end
  end

  describe "validations" do
    it "is valid with all attributes" do
      expect(order).to be_valid
    end

    it "is invalid without external_id" do
      order.external_id = nil
      expect(order).not_to be_valid
    end

    it "is invalid without merchant" do
      order.merchant = nil
      expect(order).not_to be_valid
    end

    it "is invalid without amount" do
      order.amount = nil
      expect(order).not_to be_valid
    end

    it "is invalid without order_date" do
      order.order_date = nil
      expect(order).not_to be_valid
    end

    it "has unique id" do
      duplicate_order = Order.new(
        id: order.id,
        merchant: merchant,
        amount: 20.0,
        order_date: Time.now.utc
      )
      expect(duplicate_order).not_to be_valid
    end
  end
end

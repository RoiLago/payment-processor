require "rails_helper"

RSpec.describe PaymentJob, type: :job do
  let(:date) { Date.new(2023, 11, 8) } # Wednesday
  let(:date_str) { date.to_s }

  let!(:daily_merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a62",
      reference: "daily_merchant",
      email: "daily@example.com",
      live_on: Date.new(2023,1,1), # Sunday
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 0
    )
  end

  let!(:weekly_merchant) do
    Merchant.create!(
      external_id: "86312006-4d7e-45c4-9c28-788f4aa68a63",
      reference: "weekly_merchant",
      email: "weekly@example.com",
      live_on: Date.new(2023,11,01), # Wednesday
      disbursement_frequency: DisbursementFrequency::WEEKLY,
      minimum_monthly_fee: 0
    )
  end

  let!(:inactive_merchant) do
    Merchant.create!(
      external_id: "inactive",
      reference: "inactive_merchant",
      email: "inactive@example.com",
      live_on: Date.current,
      disbursement_frequency: DisbursementFrequency::WEEKLY,
      minimum_monthly_fee: 0
    )
  end

  let!(:unpaid_order1) do
    Order.create!(
      external_id: "o1",
      merchant: daily_merchant,
      amount: 100.0,
      order_date: date
    )
  end

  let!(:unpaid_order2) do
    Order.create!(
      external_id: "o2",
      merchant: weekly_merchant,
      amount: 200.0,
      order_date: date - 3.days
    )
  end

  let!(:paid_order) do
    Payment.create!(merchant: daily_merchant, amount: 50, order_date_for_payment: date)
    Order.create!(
      external_id: "o3",
      merchant: daily_merchant,
      amount: 50,
      order_date: date,
      payment_id: Payment.last.id
    )
  end

  describe "#perform" do
    it "creates payments for eligible merchants with unpaid orders" do
      expect { PaymentJob.new.perform(date_str) }
        .to change { Payment.count }.by(2) # daily + weekly

      daily_payment = Payment.where(merchant: daily_merchant).order(created_at: :desc).first
      daily_amount = unpaid_order1.amount
      expect(daily_payment.amount).to eq(daily_amount - FeeCalculator.calculate(daily_amount))

      weekly_payment = Payment.find_by(merchant: weekly_merchant)
      total_weekly_amount = unpaid_order2.amount
      expect(weekly_payment.amount).to eq(total_weekly_amount - FeeCalculator.calculate(total_weekly_amount))

      inactive_payment = Payment.find_by(merchant: inactive_merchant)
      expect(inactive_payment).to be_nil
    end

    it "assigns payment_id to all unpaid orders in the period" do
      PaymentJob.new.perform(date_str)

      unpaid_order1.reload
      unpaid_order2.reload

      expect(unpaid_order1.payment_id).to eq(Payment.where(merchant: daily_merchant).order(created_at: :desc).first.id)
      expect(unpaid_order2.payment_id).to eq(Payment.find_by(merchant: weekly_merchant).id)
    end

    it "skips merchants that are not payable on the given date" do
      expect {
        PaymentJob.new.perform("2014-12-19")
      }.not_to change { Payment.count }
    end

    it "does not create payments for merchants with no unpaid orders" do
      merchant_no_orders = Merchant.create!(
        external_id: "86312006-4d7e-45c4-9c28-788f4aa68a64",
        reference: "empty_merchant",
        email: "empty@example.com",
        live_on: Date.new(2023,1,1),
        disbursement_frequency: DisbursementFrequency::DAILY,
        minimum_monthly_fee: 0
      )

      expect { PaymentJob.new.perform(date_str) }
        .not_to change { Payment.where(merchant: merchant_no_orders).count }
    end

    it "wraps creation in a transaction" do
      allow(Payment).to receive(:create!).and_raise(ActiveRecord::RecordInvalid)
      expect { PaymentJob.new.perform(date_str) }.to raise_error(ActiveRecord::RecordInvalid)

      unpaid_order1.reload
      expect(unpaid_order1.payment_id).to be_nil
    end
  end
end

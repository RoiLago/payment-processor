require "rails_helper"

RSpec.describe MonthlyFeeJob, type: :job do
  let(:merchant) do
    Merchant.create!(
      email: "email",
      external_id: "M001",
      reference: "MERCH1",
      live_on: previous_month_date,
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 50.0
    )
  end

  let!(:inactive_merchant) do
    Merchant.create!(
      external_id: "inactive",
      reference: "inactive_merchant",
      email: "inactive@example.com",
      live_on: Date.current,
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 0
    )
  end

  let(:previous_month_date) { Date.parse(previous_month_date_str) }
  let(:previous_month_date_str) { "2014-12-19" }

  before do
    Order.create!(
      external_id: "O001",
      merchant: merchant,
      amount: 20.0,
      fee: 0.2,
      order_date: previous_month_date.prev_day(10)
    )
  end

  it "raises an error if month is not finished yet" do
    unfinished_date = Date.current.end_of_month
    allow(Time).to receive(:now).and_return((unfinished_date - 1.days).to_time.utc)

    described_class.new.perform(unfinished_date.to_s)

    expect(Merchant).not_to receive(:find_in_batches)
  end

  it "creates a periodic fee for the previous month if month is finished" do
    allow(Time).to receive(:now).and_return(Time.current)

    expect {
      described_class.new.perform(previous_month_date_str)
    }.to change { PeriodicFee.count }.by(1)

    fee = PeriodicFee.last
    expect(fee.merchant).to eq(merchant)
    expect(fee.frequency).to eq(FeeFrequency::MONTHLY)
    expect(fee.period_start).to eq(previous_month_date.beginning_of_month)
    expect(fee.period_end).to eq(previous_month_date.end_of_month)
    expect(fee.amount).to be > 0
  end

  it "does not create a duplicate periodic fee if rerun" do
    allow(Time).to receive(:now).and_return(Time.current)

    described_class.new.perform(previous_month_date_str)
    expect {
      described_class.new.perform(previous_month_date_str)
    }.not_to change { PeriodicFee.count }
  end

  it "updates the amount for an existing PeriodicFee" do
    allow(Time).to receive(:now).and_return(Time.current)

    described_class.new.perform(previous_month_date_str)

    fee = PeriodicFee.first
    expect(fee.amount).to eq(49.8)

    Order.where(merchant: fee.merchant).update_all(fee: 0.5)

    expect {
      described_class.new.perform(previous_month_date_str)
    }.not_to change { PeriodicFee.count }

    fee.reload
    expect(fee.amount).to eq(49.5)
  end

  it "does update inactive merchant" do
    described_class.new.perform(previous_month_date_str)

    inactive_payment = PeriodicFee.find_by(merchant: inactive_merchant)
    expect(inactive_payment).to be_nil
  end
end

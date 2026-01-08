class MonthlyFeeJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  BATCH_SIZE = 100

  def perform(date_str)
    Rails.logger.info "Running monthly fee job for date: #{date_str}"
    date = Date.parse(date_str)
    end_of_month = date.end_of_month
    return if Time.now.utc.to_date <= end_of_month

    start_of_month = date.beginning_of_month
    end_of_month = date.end_of_month

    Merchant.where("live_on <= ?", date).find_in_batches(batch_size: BATCH_SIZE) do |merchants|
      merchants.each do |merchant|
        total_fee = merchant.orders.where(order_date: start_of_month..end_of_month).sum(:fee)
        next if total_fee >= merchant.minimum_monthly_fee

        amount_due = (merchant.minimum_monthly_fee - total_fee).round(2)

        PeriodicFee.upsert(
          {
            merchant_id: merchant.id,
            frequency: FeeFrequency::MONTHLY,
            amount: amount_due,
            period_start: start_of_month,
            period_end: end_of_month
          },
          unique_by: [ :merchant_id, :frequency, :period_start, :period_end ],
          update_only: [ :amount ]
        )

        Rails.logger.info "Successfully ran monthly fee job for merchant: #{merchant.reference}"
      end
    end
  end
end

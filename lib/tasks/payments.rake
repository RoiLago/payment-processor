namespace :processor do
  desc "Process old unpaid orders for a given date range"
  task backfill_payments: :environment do
    start_date = Date.parse(ENV['START_DATE'])
    end_date = Date.parse(ENV['END_DATE'])

    BATCH_SIZE = 100

    (start_date..end_date).each do |date|
      Merchant.where("live_on <= ?", date).find_in_batches(batch_size: BATCH_SIZE) do |merchants|
        merchants.each do |merchant|
          eligibility = PaymentEligibility.new(merchant, date)
          next unless eligibility.payable?

          start_period, end_period = eligibility.disbursement_period
          unpaid_orders = merchant.orders
                                  .where(payment_id: nil)
                                  .where(order_date: period)
          next if unpaid_orders.empty?

          puts "Processing orders for #{date}..."
          # This should be async in production
          PaymentJob.perform_sync(merchant.id, start_period.to_json, end_period.to_json)
        end
      end
    end
  end

  task backfill_monthly_fees: :environment do
    start_date = Date.parse(ENV['START_DATE']).beginning_of_month
    end_date = Date.parse(ENV['END_DATE']).end_of_month

    current_date = start_date
    while current_date <= end_date
      puts "Processing monthly fees for #{current_date.strftime('%B %Y')}..."
      MonthlyFeeJob.perform_sync(current_date.to_s)

      current_date = current_date.next_month.beginning_of_month
    end
  end
end

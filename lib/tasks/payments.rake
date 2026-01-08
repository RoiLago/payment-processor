namespace :processor do
  desc "Process old unpaid orders for a given date range"
  task backfill_payments: :environment do
    start_date = Date.parse(ENV['START_DATE'])
    end_date = Date.parse(ENV['END_DATE'])

    (start_date..end_date).each do |date|
      puts "Processing orders for #{date}..."
      PaymentJob.perform_sync(date.to_json)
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

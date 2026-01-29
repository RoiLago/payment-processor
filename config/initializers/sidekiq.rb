Sidekiq.configure_server do |_|
  schedule = {
    "daily_payment_processing" => {
      "class" => "PaymentJob",
      "cron"  => "0 1 * * *", # 01:00 UTC
      "queue" => "default",
      "args"  => -> {
        date = 1.day.ago.utc.to_date
        jobs = []
        batch_size = 100

        Merchant.where("live_on <= ?", date).find_in_batches(batch_size:) do |merchants|
          merchants.each do |merchant|
            eligibility = PaymentEligibility.new(merchant, date)
            next unless eligibility.payable?

            start_period, end_period = eligibility.disbursement_period
            jobs << {
              merchant_ref: merchant.reference,
              period_start: start_period.to_s,
              period_end:   end_period.to_s
            }
          end
        end
        jobs
      }
    }
  }

  Sidekiq::Cron::Job.load_from_hash(schedule)
end

# We would also need the monthly cron for fees

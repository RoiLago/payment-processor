require "sidekiq"
require "sidekiq-cron"

Sidekiq.configure_server do |_|
  schedule = {
    "daily_payment_processing" => {
      "class" => "PaymentProcessingJob",
      "cron" => "0 1 * * *", # Every day at 01:00 utc
      "queue" => "default"
    }
  }
  Sidekiq::Cron::Job.load_from_hash(schedule)

  # todo ensure it finishes before 8 utc. Circuit breaker, alert, etc
  # todo test
end

# require "sidekiq"
# require "sidekiq-cron"
#
# Sidekiq.configure_server do |_|
#   # Daily cron
#   schedule = {
#     "daily_payment_processing" => {
#       "class" => "PaymentJob",
#       "cron" => "0 1 * * *", # Every day at 01:00 utc
#       "queue" => "default",
#       "args"  => [ 1.day.ago.utc.to_date ] # Run payments done yesterday
#     }
#   }
#   Sidekiq::Cron::Job.load_from_hash(schedule)
# end
#
# # We would also need the monthly cron

class PaymentJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  BATCH_SIZE = 100

  def perform(date)
    date = Date.parse(date) if date.is_a?(String)

    Merchant.find_in_batches(batch_size: BATCH_SIZE) do |merchants|
      merchants.each do |merchant|
        eligibility = PaymentEligibility.new(merchant, date)
        next unless eligibility.payable?

        period = eligibility.disbursement_period
        unpaid_orders = merchant.orders
                                .where(payment_id: nil)
                                .where(order_date: period)
        next if unpaid_orders.empty?

        total_amount = unpaid_orders.sum(:amount)
        total_fee = unpaid_orders.sum(:fee)

        ActiveRecord::Base.transaction do
          payment = Payment.create!(
            merchant: merchant,
            amount: total_amount - total_fee,
          )

          Order.where(id: unpaid_orders.pluck(:id))
               .update_all(payment_id: payment.id)
        end
      end
    end
  end
end

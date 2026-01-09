class PaymentJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  BATCH_SIZE = 100

  def perform(date_str)
    Rails.logger.info "Running payment job for date: #{date_str}"

    date = Date.parse(date_str)
    Merchant.where("live_on <= ?", date).find_in_batches(batch_size: BATCH_SIZE) do |merchants|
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
        payable_amount = total_amount - total_fee.round(2)
        order_ids = unpaid_orders.pluck(:id)

        ActiveRecord::Base.transaction do
          payment = Payment.create!(
            merchant: merchant,
            amount: payable_amount,
            order_date_for_payment: date
          )

          Order.where(id: order_ids)
               .update_all(payment_id: payment.id)
        end

        Rails.logger.info "Successfully ran payment job for merchant: #{merchant.reference}"
      end
    end
  end
end

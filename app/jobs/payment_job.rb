class PaymentJob
  include Sidekiq::Job

  sidekiq_options queue: :default, retry: 3

  def perform(merchant_id:, start_period:, end_period:)
    Rails.logger.info "Running payment job for date: #{end_period}"

    merchant = Merchant.find_by(id: merchant_id)
    return unless merchant

    start_date = Date.parse(start_period)
    date = Date.parse(end_period)
    eligibility = PaymentEligibility.new(merchant, date)
    return unless eligibility.payable?

    unpaid_orders = merchant.orders
                            .where(payment_id: nil)
                            .where(order_date: start_date..date)
    return if unpaid_orders.empty?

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

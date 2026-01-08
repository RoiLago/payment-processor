class PaymentEligibility
  class UnsupportedPeriod < StandardError; end

  def initialize(merchant, date)
    @merchant = merchant
    @date = date
  end

  def payable?
    strategy&.payable? || false
  end

  def disbursement_period
    strategy&.disbursement_period
  end

  private

  def strategy
    @strategy ||= case @merchant.disbursement_frequency
                  when DisbursementFrequency::DAILY
                    PaymentStrategy::Daily.new(@merchant, @date)
                  when DisbursementFrequency::WEEKLY
                    PaymentStrategy::Weekly.new(@merchant, @date)
                  else
                    Rails.logger.error "Unsupported payment frequency: #{@merchant.disbursement_frequency}"
                    nil
                  end
  end
end

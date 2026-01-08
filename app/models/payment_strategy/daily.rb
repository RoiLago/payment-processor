module PaymentStrategy
  class Daily
    def initialize(_merchant, date)
      @date = date
    end

    def payable?
      true
    end

    def disbursement_period
      @date..@date
    end
  end
end
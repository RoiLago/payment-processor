module PaymentStrategy
  class Weekly
    def initialize(merchant, date)
      @merchant = merchant
      @date = date
    end

    def payable?
      @date.wday == @merchant.live_on.wday
    end

    def disbursement_period
      (@date - 6)..@date
    end
  end
end

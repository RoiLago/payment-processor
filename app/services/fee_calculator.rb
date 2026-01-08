class FeeCalculator

  RULES = [
    { start_amount: 0.0,    end_amount: 50.0,    percentage: 0.01  },
    { start_amount: 50.0,   end_amount: 300.0,   percentage: 0.0095 },
    { start_amount: 300.0,  end_amount: Float::INFINITY, percentage: 0.0085 }
  ].freeze

  def self.calculate(amount)
    rule = RULES.find { |r| r[:start_amount] <= amount && amount < r[:end_amount] }
    raise "No fee rule for amount #{amount}" unless rule

    (amount * rule[:percentage]).round(2)
  end
end

class Order < ApplicationRecord
  belongs_to :merchant
  belongs_to :payment, optional: true

  validates :external_id, presence: true
  validates :merchant, presence: true
  # Amount is the total WITHOUT subtracting fees
  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :fee, numericality: { greater_than_or_equal_to: 0 }
  validates :order_date, presence: true

  before_validation :calculate_fee, on: :create

  private

  def calculate_fee
    self.fee = FeeCalculator.calculate(amount)
  end
end

require 'ulid'

class Payment < ApplicationRecord
  attr_readonly :reference

  belongs_to :merchant
  has_many :orders

  validates :reference, uniqueness: true
  validates :paid_on, presence: true
  validates :amount, numericality: { greater_than_or_equal_to: 0 }
  validates :fee, numericality: { greater_than_or_equal_to: 0 }

  before_validation :calculate_totals, on: :create
  before_validation :generate_reference, on: :create

  def total_amount
    orders.sum(&:amount)
  end

  private

  def generate_reference
    self.reference = ULID.generate
  end

  def calculate_totals
    return if orders.empty?

    self.fee = FeeCalculator.calculate(total_amount)
    self.amount = total_amount - fee
  end
end

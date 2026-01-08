require 'ulid'

class Payment < ApplicationRecord
  attr_readonly :reference

  belongs_to :merchant
  has_many :orders

  validates :reference, uniqueness: true
  validates :amount, numericality: { greater_than_or_equal_to: 0 }
  validates :order_date_for_payment, presence: true

  before_validation :generate_reference, on: :create

  private

  def generate_reference
    self.reference = ULID.generate
  end
end

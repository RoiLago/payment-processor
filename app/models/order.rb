class Order < ApplicationRecord
  belongs_to :merchant
  belongs_to :payment, optional: true

  validates :external_id, presence: true
  validates :merchant, presence: true
  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :order_date, presence: true
end
